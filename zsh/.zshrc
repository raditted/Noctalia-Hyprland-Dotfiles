# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH

if test -n "$KITTY_INSTALLATION_DIR"; then
    export KITTY_SHELL_INTEGRATION="enabled"
    autoload -Uz -- "$KITTY_INSTALLATION_DIR"/shell-integration/zsh/kitty-integration
    kitty-integration
    unfunction kitty-integration
fi   

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="spaceship"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(
  git
  kitty
  zsh-autosuggestions
  zsh-syntax-highlighting
)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"
SPACESHIP_PROMPT_ASYNC=true

# Workaround for Zsh 5.9 zpty -r -t dropping bulk reads from fast Spaceship
# async jobs (which leaves SPACESHIP_JOBS non-empty and the `…` indicator stuck).
zmodload zsh/system
async_process_results() {
  setopt localoptions unset noshwordsplit noksharrays noposixidentifiers noposixstrings

  local worker=$1 callback=$2 caller=$3 fd data null=$'\0'
  local -a items
  integer -l len pos num_processed has_next
  typeset -gA ASYNC_PROCESS_BUFFER ASYNC_PTYS
  fd=${(k)ASYNC_PTYS[(r)$worker]}

  while { [[ -n $fd ]] && sysread -t 0 -i $fd -s 8192 data 2>/dev/null } \
     || { [[ -z $fd ]] && zpty -r -t $worker data 2>/dev/null }; do
    ASYNC_PROCESS_BUFFER[$worker]+=$data
    len=${#ASYNC_PROCESS_BUFFER[$worker]}
    pos=${ASYNC_PROCESS_BUFFER[$worker][(i)$null]}

    if (( ! len )) || (( pos > len )); then
      continue
    fi

    while (( pos <= len )); do
      items=("${(@Q)${(z)ASYNC_PROCESS_BUFFER[$worker][1,$pos-1]}}")
      ASYNC_PROCESS_BUFFER[$worker]=${ASYNC_PROCESS_BUFFER[$worker][$pos+1,$len]}

      len=${#ASYNC_PROCESS_BUFFER[$worker]}
      if (( len > 1 )); then
        pos=${ASYNC_PROCESS_BUFFER[$worker][(i)$null]}
      fi

      has_next=$(( len != 0 ))
      if (( $#items == 5 )); then
        items+=($has_next)
        $callback "${(@)items}"
        (( num_processed++ ))
      elif [[ -z $items ]]; then
      else
        $callback "[async]" 1 "" 0 "$0:$LINENO: error: bad format, got ${#items} items (${(q)items})" $has_next
      fi
    done
  done

  (( num_processed )) && return 0
  [[ $caller = trap || $caller = watcher ]] && return 0
  return 1
}

# Fix low-contrast Fedora LS_COLORS on dark/pastel themes (e.g. ow=34;42 -> blue on green)
# and use a crisp high-contrast highlight for zsh menu completion selection
if [[ -n "$LS_COLORS" ]]; then
  typeset -a _lsc_entries
  _lsc_entries=(${(s.:.)LS_COLORS})
  _lsc_entries=(${_lsc_entries:#(ow|st|su)=*} ow='01;04;34' st='30;44' su='30;41')
  export LS_COLORS="${(j.:.)_lsc_entries}:"
  unset _lsc_entries
fi
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS} "ma=1;38;2;13;18;28;48;2;115;208;255"

# Pre-declare Spaceship prompt globals so zsh-syntax-highlighting's
# warncreateglobal option does not warn during async prompt redraws
typeset -g _spaceship_prompt_opened="" _spaceship_rprompt_opened="" symbol=""

# Zsh autosuggestions & syntax highlighting (tuned for dark frosted Kitty / Ayu Mirage)
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#6e7e99'
bindkey '^ ' autosuggest-accept

typeset -gA ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[arg0]='fg=#a6cc70,bold'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#f28779,bold'
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=#cfbafa,bold'
ZSH_HIGHLIGHT_STYLES[precommand]='fg=#a6cc70,underline'
ZSH_HIGHLIGHT_STYLES[autodirectory]='fg=#a6cc70,underline'
ZSH_HIGHLIGHT_STYLES[suffix-alias]='fg=#a6cc70,underline'
ZSH_HIGHLIGHT_STYLES[path]='fg=#90e1c6,underline'
ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=#73d0ff'
ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=#73d0ff'
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=#ffd580'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=#ffd580'
ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg=#ffd580'
ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=#ffd580'
ZSH_HIGHLIGHT_STYLES[redirection]='fg=#ffd580'
ZSH_HIGHLIGHT_STYLES[globbing]='fg=#d4bfff'
ZSH_HIGHLIGHT_STYLES[comment]='fg=#8694ab'

# Bat: syntax-highlighted cat & man pages matching Kitty's palette
if (( $+commands[bat] )); then
  alias cat='bat --paging=never'
  export MANROFFOPT="-c"
  export MANPAGER="sh -c 'col -bx | bat -l man -p'"
fi

# Optional CLI upgrades (activate automatically once installed via dnf)
if (( $+commands[eza] )); then
  alias ls='eza --icons=auto --group-directories-first'
  alias ll='eza -la --icons=auto --group-directories-first --git'
  alias la='eza -a --icons=auto --group-directories-first'
  alias lt='eza --tree --level=2 --icons=auto --group-directories-first'
fi
if (( $+commands[fzf] )); then
  export FZF_DEFAULT_OPTS="--color=bg+:#1e2638,bg:#131824,spinner:#90e1c6,hl:#73d0ff,fg:#e6ebf5,header:#73d0ff,info:#ffd580,pointer:#73d0ff,marker:#a6cc70,fg+:#ffffff,prompt:#73d0ff,hl+:#73d0ff"
  source <(fzf --zsh) 2>/dev/null || {
    [[ -f /usr/share/fzf/shell/key-bindings.zsh ]] && source /usr/share/fzf/shell/key-bindings.zsh
    [[ -f /usr/share/fzf/shell/completion.zsh ]] && source /usr/share/fzf/shell/completion.zsh
  }
fi
if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh)"
fi

# Added by LM Studio CLI (lms)
export PATH="$PATH:/home/radithya/.lmstudio/bin"
# End of LM Studio CLI section

# 9router Configuration
export OPENAI_BASE_URL="http://localhost:20128/v1"
export OPENAI_API_BASE="http://localhost:20128/v1"
export OPENAI_API_KEY="${OPENAI_API_KEY:-}"



# Added by Antigravity CLI installer
export PATH="/home/radithya/.local/bin:$PATH"

. "$HOME/.local/share/../bin/env"
