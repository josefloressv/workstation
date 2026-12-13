#!/bin/bash
# Claude Code status line. Reads the session JSON on stdin, prints one line.
# Runs often, so: no network, few processes. Works with macOS bash 3.2.
#
# To be warned when the active gh account doesn't match the folder, create
# ~/.config/claude-statusline/gh-accounts with one "<folder> <github-user>" per
# line. It is private: do not commit it.

PATH="/opt/homebrew/bin:$PATH" # for jq, also when not started from a shell
claude_dir="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
US=$'\x1f' # field separator: unlike tab, `read` keeps empty fields

red=$'\e[31m' green=$'\e[32m' yellow=$'\e[33m' blue=$'\e[34m' magenta=$'\e[35m'
cyan=$'\e[36m' orange=$'\e[38;5;208m' bold=$'\e[1m' dim=$'\e[2m' off=$'\e[0m'

line=""
add() { line+="${line:+ ${dim}│${off} }$1"; }

# Seconds -> 3d11h, 2h13m or 45m
duration() {
  local s=$1
  if ((s >= 86400)); then REPLY="$((s / 86400))d$((s % 86400 / 3600))h"
  elif ((s >= 3600)); then REPLY="$((s / 3600))h$((s % 3600 / 60))m"
  else REPLY="$((s / 60))m"; fi
}

# label percent -> "label ▓▓▓░░░░░░░ 30%"
bar() {
  local pct=$2 filled i color=$green cells=""
  ((pct >= 50)) && color=$yellow
  ((pct > 80)) && color=$red
  filled=$(((pct + 5) / 10))
  ((filled > 10)) && filled=10
  for ((i = 0; i < 10; i++)); do
    if ((i < filled)); then cells+="▓"; else cells+="░"; fi
  done
  REPLY="$1 ${color}${cells} ${pct}%${off}"
}

fields=$(jq -r --arg us "$US" '
  def pct: if type == "number" then round else "" end;
  def left:
    (if type == "string" then (try fromdateiso8601 catch null) else . end)
    | if type == "number" and . > now then . - now | floor else "" end;
  [ .workspace.current_dir // .cwd // "",
    .model.display_name // "",
    .effort.level // "",
    (.context_window.used_percentage | pct),
    (.rate_limits.five_hour | (.used_percentage | pct), (.resets_at | left)),
    (.rate_limits.seven_day | (.used_percentage | pct), (.resets_at | left)),
    .cost.total_cost_usd // ""
  ] | map(tostring) | join($us)')
IFS=$US read -r dir model effort ctx h5 h5_left d7 d7_left cost <<<"$fields"

# 0. Label for the work account (the `claudio` command)
[[ ${claude_dir%/} == "$HOME/.claude-work" ]] && add "${bold}${orange}WORK${off}"

# 1-3. Folder, git branch and state, Jira ticket
if [[ -n $dir ]]; then
  segment="${bold}${cyan}${dir##*/}${off}"
  branch="" oid="" dirty="" ahead=0 behind=0
  while IFS= read -r l; do
    case $l in
      "# branch.oid "*) oid=${l#\# branch.oid } ;;
      "# branch.head "*) branch=${l#\# branch.head } ;;
      "# branch.ab "*) read -r _ _ ahead behind <<<"$l"; ahead=${ahead#+} behind=${behind#-} ;;
      "#"*) ;;
      ?*) dirty=1; break ;;
    esac
  done < <(git --no-optional-locks -C "$dir" status --porcelain=v2 --branch 2>/dev/null)
  if [[ -n $branch ]]; then
    [[ $branch == "(detached)" ]] && branch=${oid:0:7}
    segment+=" ${magenta}${branch}${off}"
    [[ -n $dirty ]] && segment+=" ${yellow}●${off}"
    ((ahead > 0)) && segment+=" ${green}↑${ahead}${off}"
    ((behind > 0)) && segment+=" ${red}↓${behind}${off}"
  fi
  add "$segment"
  ticket='(^|/)([A-Z][A-Z0-9]+-[0-9]+)'
  [[ $branch =~ $ticket ]] && add "${bold}${blue}${BASH_REMATCH[2]}${off}"
fi

# 4. AWS profile and time left on its SSO login
if [[ -n $AWS_PROFILE ]]; then
  color=$orange
  shopt -s nocasematch
  [[ $AWS_PROFILE == *prod* && ! $AWS_PROFILE =~ non[-_]?prod ]] && color="${bold}${red}"
  shopt -u nocasematch
  segment="${color}aws:${AWS_PROFILE%.*}${off}"

  # The URL is in the profile itself or in the [sso-session] it points to.
  url=$(awk -v want="profile $AWS_PROFILE" '
    /^[ \t]*\[/ { gsub(/^[ \t]*\[|\][ \t]*$/, ""); section = $0; next }
    { eq = index($0, "="); if (!eq) next
      k = substr($0, 1, eq - 1); v = substr($0, eq + 1); gsub(/[ \t]/, "", k); gsub(/^[ \t]+|[ \t]+$/, "", v) }
    k == "sso_start_url" { urls[section] = v }
    k == "sso_session" && section == want { session = "sso-session " v }
    END { print (want in urls) ? urls[want] : urls[session] }
  ' "${AWS_CONFIG_FILE:-$HOME/.aws/config}" 2>/dev/null)
  if [[ -n $url ]]; then
    # Newest matching token; "/start", "/start/" and "/start/#" are the same portal.
    sso_left=$(cat "$HOME"/.aws/sso/cache/*.json 2>/dev/null | jq -rs --arg url "$url" '
      def norm: sub("[/#]+$"; "");
      [ .[] | select(.accessToken and .startUrl and (.startUrl | norm) == ($url | norm))
        | .expiresAt | sub("\\.[0-9]+"; "") | sub("(UTC|\\+00:00)$"; "Z") | fromdateiso8601
      ] | max // empty | . - now | floor' 2>/dev/null)
    if [[ -n $sso_left ]]; then
      if ((sso_left <= 0)); then
        segment+=" ${red}SSO expired${off}"
      else
        color=$dim
        ((sso_left < 1800)) && color=$yellow
        duration "$sso_left"
        segment+=" ${color}⏳${REPLY}${off}"
      fi
    fi
  fi
  add "$segment"
fi

# 5. Active gh account, and whether it is the right one for this folder
gh_user=$(awk '/^[^ ]/ { host = $1 } host == "github.com:" && /^    user:/ { print $2; exit }' \
  "${GH_CONFIG_DIR:-$HOME/.config/gh}/hosts.yml" 2>/dev/null)
if [[ -n $gh_user ]]; then
  expected="" longest=0
  accounts="$HOME/.config/claude-statusline/gh-accounts"
  if [[ -r $accounts ]]; then
    while read -r folder user; do
      [[ -z $user || $folder == \#* ]] && continue
      # shellcheck disable=SC2088 # a literal ~ read from the file
      [[ $folder == "~/"* ]] && folder="$HOME/${folder:2}"
      folder=${folder%/}
      if [[ "$dir/" == "$folder/"* ]] && ((${#folder} > longest)); then
        expected=$user longest=${#folder}
      fi
    done <"$accounts"
  fi
  if [[ -n $expected && $expected != "$gh_user" ]]; then
    add "${red}gh:${gh_user} ⚠${off}"
  else
    add "${dim}gh:${gh_user}${off}"
  fi
fi

# 6-7. Model and effort
[[ -n $model ]] && add "${blue}${model}${off}"
[[ -z $effort ]] && effort=$(jq -r '.effortLevel // empty' "$claude_dir/settings.json" 2>/dev/null)
[[ -n $effort ]] && add "$effort"

# 8-9. Context and plan usage
[[ -n $ctx ]] && { bar ctx "$ctx"; add "$REPLY"; }
usage() {
  [[ -n $2 ]] || return
  bar "$1" "$2"
  local text=$REPLY
  [[ -n $3 ]] && { duration "$3"; text+=" ${dim}↻${REPLY}${off}"; }
  add "$text"
}
usage 5h "$h5" "$h5_left"
usage 7d "$d7" "$d7_left"

# 10. Cost
[[ -n $cost ]] && add "$(LC_ALL=C printf '$%.2f' "$cost")"

printf '%s\n' "$line"
