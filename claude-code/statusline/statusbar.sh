#!/usr/bin/env bash
# OPTIONAL Claude Code status bar (The Governance doctrine pack). Not installed by default.
# Shows: plan or API cost estimate, model + effort, CTX / 5H / WK usage rings with reset times,
# CPU / GPU / RAM / SWAP rings, and the project folder. Shrinks to fit narrow windows.
# Customize with environment variables (set them where you launch Claude Code):
#   STATUSLINE_ROWS=1|2|3         1 = one line (default), 2 or 3 = more rows / more detail
#   STATUSLINE_HIDE=cost,effort,cpu,gpu,ram,swap,folder,ctx,5h,wk   comma list of parts to hide
#   touch ~/.local/state/claude-statusline/PRICE_OFF   hide the API cost estimate
# Setup: see claude-code/statusline/README.md
umask 077
d="$HOME/.local/state/claude-statusline"; mkdir -p "$d"
in=$(cat)
hide=",${STATUSLINE_HIDE,,},"; hid(){ [[ $hide == *",$1,"* ]]; }
# Single jq call: extract sanitized session_id + display fields (at most 1 jq, 0 git).
IFS=$'\x1f' read -r sid_raw model eff dir ctx h5 h5r wk wkr cents cache ver < <(printf '%s' "$in" | jq -r '
  def s: if type=="string" then (explode|map(select((.>=32 and .<127) or (.>=160 and .<8192) or .>8303))|implode|.[0:40]) else "" end;
  def n: if type=="number" and .>=0 and .<1e12 then (floor|tostring) else "" end;
  def p: if type=="number" and .>=0 then ([.,100]|min|floor|tostring) else "" end;
  def o(f): (try f catch null);
  [(o(.session_id)//"unknown"|if type=="string" then gsub("[^A-Za-z0-9-]";"")|.[0:100] else "unknown" end),
   (o(.model.display_name)|s),(o(.effort.level)|s),
   (o(.workspace.project_dir)//o(.workspace.current_dir)//o(.cwd)|if type=="string" then . else "" end|gsub("[\\x00-\\x1f]";"")),
   (o(.context_window.used_percentage)|p),(o(.rate_limits.five_hour.used_percentage)|p),(o(.rate_limits.five_hour.resets_at)|n),
   (o(.rate_limits.seven_day.used_percentage)|p),(o(.rate_limits.seven_day.resets_at)|n),
   (o(.cost.total_cost_usd)|if type=="number" and .>=0 and .<=9999999.99 then (.*100|round|tostring) else "" end),
   (o(.prompt_cache.hit_ratio)|if type=="number" then (.*100|p) else "" end),(o(.version)|s)]|join("\u001f")' 2>/dev/null)
sid=$(printf '%s' "${sid_raw:-unknown}" | tr -cd 'A-Za-z0-9-')
# The 2-second timer repeats the same input: save it only when more than the running clock changed.
old=
[ -r "$d/${sid:-unknown}.json" ] && old=$(<"$d/${sid:-unknown}.json")
k='"total_duration_ms":'; a1=${in%%"$k"*} a2=${in#*"$k"} b1=${old%%"$k"*} b2=${old#*"$k"}
[ "$a1${a2#*,}" = "$b1${b2#*,}" ] || { tmp=$(mktemp "$d/.tmp.XXXXXX") && printf '%s\n' "$in" > "$tmp" && mv -f "$tmp" "$d/${sid:-unknown}.json" && cp -f "$d/${sid:-unknown}.json" "$d/latest.json"; }
[ -e "$d/PRICE_OFF" ] && cents=
# Subscription: show the plan name, not dollars. API key: show the API cost estimate.
# $d/PLAN holds "<checked-at> <login method> <plan>" from `claude auth status` (no token, email or ID kept),
# rechecked in the background at most every 6 hours, with a 15-second limit.
read -r pt auth plan 2>/dev/null < "$d/PLAN"
[[ $pt =~ ^[0-9]{1,12}$ ]] || pt=0; [[ $auth =~ ^[A-Za-z0-9._-]{1,30}$ ]] || auth=-; [[ $plan =~ ^[A-Za-z0-9\ ._-]{1,20}$ ]] || plan=
printf -v now '%(%s)T' -1
if ((now-pt>21600 || pt>now)); then
  printf '%s %s %s\n' "$now" "$auth" "$plan" > "$d/.plan.$$" && mv -f "$d/.plan.$$" "$d/PLAN"
  ( cb=$(command -v claude) || cb=$HOME/.local/bin/claude
    [ -x "$cb" ] || exit 0
    v=$(env -u ANTHROPIC_API_KEY -u ANTHROPIC_AUTH_TOKEN timeout -k 2 15 "$cb" auth status | jq -r 'select(.loggedIn==true)|[(.authMethod//"-"),(.planTier//.subscriptionType//"")]|map(tostring|gsub("[^A-Za-z0-9._-]";"")|.[0:20])|join(" ")')
    [ -n "$v" ] && printf '%s %s\n' "$now" "$v" > "$d/.plan.$$" && mv -f "$d/.plan.$$" "$d/PLAN" ) </dev/null >/dev/null 2>&1 &
fi
sub=
if [ -n "$h5$wk" ]; then sub=1 # only subscriptions send 5-hour and weekly limits
elif [[ -z $ANTHROPIC_API_KEY$ANTHROPIC_AUTH_TOKEN$CLAUDE_CODE_USE_BEDROCK$CLAUDE_CODE_USE_VERTEX$CLAUDE_CODE_USE_FOUNDRY ]]; then
  case $auth in claude.ai) sub=1 ;; -) cents= ;; esac # login type not known yet: show neither
fi

w=${COLUMNS:-100}; [[ $w =~ ^[0-9]{1,4}$ ]] || w=100; w=$((10#$w-4)); ((w<20)) && w=20
R=$'\e[0m'; c(){ printf -v "$1" '\e[%sm' "$2"; }
c LB '38;2;130;165;225'; c DM '38;2;115;125;150'; c SP '38;2;255;255;255'
c TX '38;2;220;228;242'; c CY '38;2;90;210;225'; c PU '1;38;2;195;160;255'
c GR '38;2;115;215;165'; c YL '38;2;250;200;85'; c YLB '1;38;2;250;200;85'
c RD '1;38;2;255;105;110'; c HI '1;38;2;20;24;36;48;2;245;198;92'

out=; len=0; nl=
add(){ # plain, colored: add semantic group separated by white │ only when it fits
  local g=0; ((len)) && g=3; ((len+g+${#1}>w)) && return 1
  ((len)) && out+=" ${SP}│${R} "; out+=$2$R; ((len+=g+${#1})); return 0; }
row(){ ((len)) && { printf '%s%s' "$nl" "$out"; nl=$'\n'; }; out=; len=0; }

RING=(󰄰 󰪞 󰪟 󰪠 󰪡 󰪢 󰪣 󰪤 󰪥)
fmt_gauge(){ # out_plain_var out_color_var label pct note
  local _lbl=$3 _pct=$4 _note=$5
  { [ -n "$_pct" ] && ! hid "${_lbl,,}"; } || { printf -v "$1" ''; printf -v "$2" ''; return 1; }
  local k=$CY v=$TX i=$(((_pct*8+50)/100)) g
  ((_pct>=70)) && k=$YL v=$YLB; ((_pct>=90)) && k=$RD v=$RD
  ((_pct>0 && i<1)) && i=1; ((_pct<100 && i>7)) && i=7
  g=${RING[i]}
  printf -v "$1" '%s %s %s%%%s' "$_lbl" "$g" "$_pct" "${_note:+ $_note}"
  printf -v "$2" '%s%s %s%s %s%s%%%s' "$LB" "$_lbl" "$k" "$g" "$v" "$_pct" "${_note:+ $DM$_note}"
}

add_usage_gauges(){ # show_notes(1/0): CTX, 5H, WK as one tight cluster
  local notes=$1 p1 c1 p2 c2 p3 c3 gp= gc= n5= nw=
  ((notes)) && { n5=$t5; nw=$tw; }
  fmt_gauge p1 c1 CTX "$ctx" ""
  fmt_gauge p2 c2 5H "$h5" "$n5"
  fmt_gauge p3 c3 WK "$wk" "$nw"
  for idx in 1 2 3; do
    local pp cc; eval "pp=\$p$idx; cc=\$c$idx"
    [ -n "$pp" ] || continue
    [ -n "$gp" ] && { gp+="  "; gc+="$R  "; }
    gp+="$pp"; gc+="$cc"
  done
  [ -n "$gp" ] || return 0
  add "$gp" "$gc" && return 0
  if ((notes)); then add_usage_gauges 0 && return 0; fi
  gp=; gc=
  for idx in 1 2 3; do
    local pp cc; eval "pp=\$p$idx; cc=\$c$idx"
    [ -n "$pp" ] || continue
    [ -n "$gp" ] && { gp+=" "; gc+="$R "; }
    gp+="$pp"; gc+="$cc"
  done
  [ -n "$gp" ] && add "$gp" "$gc"
}

add_mem_gauges(){ # CPU, GPU, RAM and SWAP as one tight cluster; too narrow: SWAP, then GPU, then CPU go
  local p1 c1 p2 c2 p3 c3 p4 c4 gp gc set idx pp cc
  fmt_gauge p1 c1 CPU "$cpu" ""
  fmt_gauge p2 c2 GPU "$gpu" ""
  fmt_gauge p3 c3 RAM "$ram" ""
  fmt_gauge p4 c4 SWAP "$swp" ""
  for set in "1 2 3 4" "1 2 3" "1 3" 3; do
    gp=; gc=
    for idx in $set; do
      pp=p$idx; cc=c$idx; pp=${!pp}; cc=${!cc}
      [ -n "$pp" ] || continue
      [ -n "$gp" ] && { gp+="  "; gc+="$R  "; }
      gp+="$pp"; gc+="$cc"
    done
    [ -n "$gp" ] && add "$gp" "$gc" && return 0
  done
  return 0
}

short_eff(){
  case "${1,,}" in
    low) printf 'LOW' ;; medium) printf 'MED' ;; high) printf 'HI' ;; xhigh) printf 'XHI' ;; max) printf 'MAX' ;;
    *) printf '%s' "${1^^}" ;;
  esac
}

add_identity(){ # mode: full_strip | pill | short_pill
  local mode=$1 ip= ic=
  [ -n "$model" ] && { ip="${model^^}"; ic="$PU${model^^}$R"; }
  hid effort && eff=
  if [ -n "$eff" ]; then
    local ep= eq=
    if [ "$mode" = full_strip ]; then
      case " low medium high xhigh max " in
        *" $eff "*)
          for l in low medium high xhigh max; do
            [ -n "$ep" ] && { ep+=" "; eq+="$R "; }
            if [ "$l" = "$eff" ]; then ep+=" ${l^^} "; eq+="$HI ${l^^} $R"
            else ep+="${l^^}"; eq+="$DM${l^^}"; fi
          done ;;
        *) ep=" ${eff^^} "; eq="$HI ${eff^^} $R" ;;
      esac
    elif [ "$mode" = short_pill ]; then
      local se; se=$(short_eff "$eff")
      ep=" $se "; eq="$HI $se $R"
    else
      ep=" ${eff^^} "; eq="$HI ${eff^^} $R"
    fi
    [ -n "$ip" ] && { ip+=" $ep"; ic+=" $eq"; } || { ip="$ep"; ic="$eq"; }
  fi
  [ -n "$ip" ] && add "$ip" "$ic"
}

add_cost(){ # style: long | mid | short
  hid cost && return 0
  if [ -n "$sub" ]; then
    local n="${plan:+${plan^^} }PLAN"; n="${n//_/ }"; [ "$auth" = claude.ai ] || n=PLAN
    add "$n" "$GR$n"; return 0
  fi
  [ -n "$cents" ] || return 0
  local style=$1 i=$((cents/100)) m
  while [[ $i =~ ^([0-9]+)([0-9]{3})(.*)$ ]]; do i="${BASH_REMATCH[1]},${BASH_REMATCH[2]}${BASH_REMATCH[3]}"; done
  printf -v m '≈$%s.%02d' "$i" $((cents%100))
  case "$style" in
    long)  add "API COST $m est, this session" "${LB}API COST $TX$m$DM est, this session" ;;
    mid)   add "API COST $m est" "${LB}API COST $TX$m$DM est" ;;
    short) add "API $m est" "${LB}API $TX$m$DM est" ;;
  esac
}

add_loc(){ # main project folder only (no git branch)
  hid folder && return 0
  [ -n "$dir" ] || return 0
  local f=${dir##*/}
  f=${f//[^[:alnum:] ._-]/}; f=${f:0:24}; f=${f:-/}
  add "$f" "$TX$f"
}

rows=${STATUSLINE_ROWS:-1}; [[ $rows = [123] ]] || rows=1
# RAM and SWAP in use from /proc/meminfo (pure bash, no extra program).
ram= swp= mt= ma= st= sf=
if [ -r /proc/meminfo ]; then
  while read -r k v _; do
    case $k in
      MemTotal:) mt=$v ;; MemAvailable:) ma=$v ;;
      SwapTotal:) st=$v ;; SwapFree:) sf=$v; break ;;
    esac
  done < /proc/meminfo
  if [[ $mt =~ ^[1-9][0-9]*$ && $ma =~ ^[0-9]+$ ]]; then
    ram=$(((mt-ma)*100/mt)); ((ram<0)) && ram=0; ((ram>100)) && ram=100
  fi
  if [[ $st =~ ^[1-9][0-9]*$ && $sf =~ ^[0-9]+$ ]]; then
    swp=$(((st-sf)*100/st)); ((swp<0)) && swp=0; ((swp>100)) && swp=100
  fi
fi
# CPU and GPU load: one sample shared by all sessions (file in RAM), renewed when a second old.
# CPU = busy share since the last sample; an old sample is replaced by a fresh 0.15 s one.
cpu= gpu=
cpu_ticks(){ local _ u n s i w q sq st; read -r _ u n s i w q sq st _ < /proc/stat && tot=$((u+n+s+i+w+q+sq+st)) && bus=$((tot-i-w)); }
hw="${XDG_RUNTIME_DIR:-$d}/statusbar-hw"; ms=${EPOCHREALTIME//[^0-9]/}; ms=${ms%???}
read -r hm hb ht hc hg 2>/dev/null < "$hw"
[[ "$hm $hb $ht" =~ ^[0-9]{13}\ [0-9]{1,18}\ [0-9]{1,18}$ ]] || hm=0
[[ $hc =~ ^[0-9]{1,3}$ ]] || hc=; [[ $hg =~ ^[0-9]{1,3}$ ]] || hg=
if ((ms>=hm && ms-hm<1000)); then cpu=$hc gpu=$hg
elif [ -r /proc/stat ] && cpu_ticks; then
  if ((ms<hm || ms-hm>8000 || tot<=ht)); then hb=$bus ht=$tot; read -rt 0.15 _ <> <(:); cpu_ticks; fi
  ((tot>ht && bus>=hb)) && cpu=$(((bus-hb)*100/(tot-ht)))
  if command -v nvidia-smi >/dev/null; then gpu=$(timeout 1 nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits 2>/dev/null); gpu=${gpu%%$'\n'*}
  else for f in /sys/class/drm/card*/device/gpu_busy_percent; do [ -r "$f" ] && read -r gpu < "$f" && break; done; fi 2>/dev/null
  [[ $gpu =~ ^[0-9]{1,3}$ ]] || gpu=
  printf '%s %s %s %s %s\n' "$ms" "$bus" "$tot" "${cpu:--}" "${gpu:--}" > "$hw.$$" 2>/dev/null && mv -f "$hw.$$" "$hw"
fi
t5= tw=
[ -n "$h5r" ] && printf -v t5 '↻%(%-I:%M%P)T' "$h5r"
[ -n "$wkr" ] && printf -v tw '↻%(%a %-I%P)T' "$wkr"

# One-line progressive shortening ladder (4 tiers; CPU, GPU, RAM & SWAP kept on every one-line tier):
#   1: plan or full cost + full effort strip + usage w/ reset + CPU/GPU/RAM/SWAP + project folder
#   2: plan or full cost + current effort pill + usage w/ reset + CPU/GPU/RAM/SWAP + project folder
#   3: plan or short cost ("est") + current effort pill + usage w/ reset + CPU/GPU/RAM/SWAP + project folder
#   4: plan or short cost ("est") + short effort pill + usage (no reset) + CPU/GPU/RAM/SWAP + project folder
if [ "$rows" = 1 ]; then
  full=$w; w=9999
  for tier in 1 2 3 4; do
    out=; len=0
    case $tier in
      1) add_cost mid; add_identity full_strip; add_usage_gauges 1; add_mem_gauges; add_loc ;;
      2) add_cost mid; add_identity pill; add_usage_gauges 1; add_mem_gauges; add_loc ;;
      3) add_cost short; add_identity pill; add_usage_gauges 1; add_mem_gauges; add_loc ;;
      4) add_cost short; add_identity short_pill; add_usage_gauges 0; add_mem_gauges; add_loc ;;
    esac
    ((len && len<=full)) && { printf '%s\n' "$out"; exit 0; }
  done
  w=$full; rows=2; out=; len=0
fi

# Two- or three-line fallback (narrow windows or STATUSLINE_ROWS=2/3):
if [ "$rows" = 2 ]; then
  if ((w>=50)); then
    add_cost mid; add_identity pill
  else
    add_cost short; add_identity short_pill
  fi
else
  [ -n "$sub" ] && add_cost short
  ((w>=76)) && add_identity full_strip || add_identity pill
fi
row
# Row 2: prefer all 7 circles (with reset times if they fit, else without reset times);
# drop SWAP/GPU/CPU only when they cannot fit on Row 2.
if [ -n "$ctx$h5$wk" ]; then
  save_w=$w; w=9999; out=; len=0
  add_usage_gauges 1; add_mem_gauges
  if ((len>save_w)); then
    out=; len=0; add_usage_gauges 0; add_mem_gauges
  fi
  if ((len>save_w)); then
    w=$save_w; out=; len=0; add_usage_gauges 0; add_mem_gauges
  else
    w=$save_w
  fi
else
  add_mem_gauges
fi
if [ "$rows" = 3 ]; then
  row
  [ -n "$sub" ] || add_cost long
  [ -n "$cache" ] && add "CACHE $cache%" "${LB}CACHE $GR$cache%"
  [ -n "$ver" ] && add "CC $ver" "${DM}CC $ver"
fi
add_loc || { row; add_loc; } # the project folder always comes last
row; [ -n "$nl" ] || printf 'Claude'; printf '\n'; exit 0
