# Shell colours that follow Noctalia. Everything here uses the terminal's 16 colours,
# which Noctalia regenerates (Ghostty theme), so dark/light/wallpaper changes apply
# automatically. Old fixed Nocturne colours: ~/.config/nocturne/env.bash
#   2 = primary   3 = secondary   4 = tertiary   5/6 = accents   1 = error   8 = outline
export LS_COLORS='rs=0:di=1;32:ln=36:mh=36:pi=33:so=35:do=35:bd=33:cd=33:or=31;9:mi=31:su=1;31:sg=1;31:ow=1;32:tw=1;32:st=1;32:ex=1;34:*.tar=35:*.tgz=35:*.zip=35:*.zst=35:*.gz=35:*.xz=35:*.bz2=35:*.7z=35:*.rar=35:*.iso=35:*.png=34:*.jpg=34:*.jpeg=34:*.gif=34:*.webp=34:*.svg=34:*.avif=34:*.mp4=33:*.mkv=33:*.webm=33:*.mov=33:*.mp3=33:*.flac=33:*.wav=33:*.ogg=33:*.opus=33:*.md=36:*.txt=36:*.pdf=36:*.json=37:*.toml=37:*.yaml=37:*.yml=37:*.conf=37:*.lock=90:*.log=90:*.bak=90:*.tmp=90:*.old=90'
export BAT_THEME=ansi
export FZF_DEFAULT_OPTS="--color=fg:7,fg+:15,bg:-1,bg+:0,hl:2,hl+:2,info:4,marker:2,prompt:2,spinner:4,pointer:2,header:3,border:8,label:7,query:15,gutter:-1,scrollbar:8,separator:8,preview-border:8,preview-label:2 \
  --height=60% --layout=reverse --border=rounded --info=inline-right \
  --prompt='❯ ' --pointer='▌' --marker='┃ ' --separator='─' --scrollbar='│' \
  --preview-window='right,55%,border-left' --bind='ctrl-/:toggle-preview'"
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:300 {}' --border-label=' files '"
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always --icons=always {}' --border-label=' dirs '"
