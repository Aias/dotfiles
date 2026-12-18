#!/bin/bash

# Dotfiles installation script
# Creates symlinks from dotfiles repo to home directory

set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ─────────────────────────────────────────────────────────────
# Output helpers
# ─────────────────────────────────────────────────────────────

# Colors (auto-disable if not a terminal)
if [[ -t 1 ]]; then
    GREEN='\033[0;32m'
    RED='\033[0;31m'
    YELLOW='\033[0;33m'
    CYAN='\033[0;36m'
    BOLD='\033[1m'
    DIM='\033[2m'
    RESET='\033[0m'
else
    GREEN='' RED='' YELLOW='' CYAN='' BOLD='' DIM='' RESET=''
fi

section() {
    printf "\n${BOLD}%s${RESET}\n" "$1"
}

success() {
    printf "  ${GREEN}✓${RESET} %s\n" "$1"
}

success_dim() {
    # For "exists" or "no change" cases - dimmed annotation
    printf "  ${GREEN}✓${RESET} %s ${DIM}%s${RESET}\n" "$1" "$2"
}

info() {
    printf "  ${CYAN}→${RESET} %s\n" "$1"
}

warn() {
    printf "  ${YELLOW}!${RESET} %s\n" "$1"
}

error() {
    printf "  ${RED}✗${RESET} %s\n" "$1"
}

# ─────────────────────────────────────────────────────────────
# Ensure required tools are installed (system-wide)
# ─────────────────────────────────────────────────────────────

ensure_homebrew() {
    if ! command -v brew >/dev/null 2>&1; then
        echo "Homebrew is required to install dependencies. Install from https://brew.sh and rerun."
        exit 1
    fi
}

install_bun() {
    if ! command -v bun >/dev/null 2>&1; then
        info "Installing bun..."
        curl -fsSL https://bun.sh/install | bash
    fi
}

install_cursor() {
    # cursor.com/install sets up both the `cursor` shim and `agent` binary
    # in ~/.local/bin, with versioned agent bundles in ~/.local/share/cursor-agent/
    if [[ ! -x "$HOME/.local/bin/agent" ]]; then
        info "Installing Cursor CLI + agent..."
        curl -fsSL https://cursor.com/install | bash
    fi
}

install_antigravity() {
    if ! command -v agy >/dev/null 2>&1; then
        info "Installing Antigravity CLI..."
        curl -fsSL https://antigravity.google/cli/install.sh | bash
    fi
}

install_bun_globals() {
    [[ -x "$HOME/.bun/bin/agent-browser" ]] || bun install -g agent-browser
}

install_dependencies() {
    section "Dependencies"
    ensure_homebrew
    brew bundle install --file="$DOTFILES_DIR/Brewfile" 2>&1 | grep -E "^(Using|Installing|Upgrading|Error)" | sed 's/^/  /'
    local brew_status=${PIPESTATUS[0]}
    install_bun
    install_bun_globals
    install_cursor
    install_antigravity
    if [[ $brew_status -eq 0 ]]; then
        success "Dependencies installed"
    else
        error "brew bundle failed"
    fi
}

if [[ "${SKIP_DEPENDENCY_INSTALL:-0}" != "1" ]]; then
    install_dependencies
fi

bun "$DOTFILES_DIR/agents/compile-global.ts"

# Create backup directory
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
BACKUP_CREATED=false

backup_and_link() {
    local source="$1"
    local target="$2"
    local label="$3"

    if [[ -e "$target" && ! -L "$target" ]]; then
        if [[ "$BACKUP_CREATED" == "false" ]]; then
            mkdir -p "$BACKUP_DIR"
            BACKUP_CREATED=true
        fi
        mv "$target" "$BACKUP_DIR/"
        info "Backed up existing $label"
    fi

    if [[ -L "$target" ]]; then
        rm "$target"
    fi

    mkdir -p "$(dirname "$target")"
    ln -s "$source" "$target"
    success "$label"
}

backup_and_copy() {
    local source="$1"
    local target="$2"
    local label="$3"

    if [[ -e "$target" && ! -L "$target" ]]; then
        if [[ "$BACKUP_CREATED" == "false" ]]; then
            mkdir -p "$BACKUP_DIR"
            BACKUP_CREATED=true
        fi
        mv "$target" "$BACKUP_DIR/"
        info "Backed up existing $label"
    fi

    if [[ -L "$target" ]]; then
        rm "$target"
    fi

    mkdir -p "$(dirname "$target")"
    cp "$source" "$target"
    success_dim "$label" "(copied)"
}

# ─────────────────────────────────────────────────────────────
# Symlinks from links.txt
# ─────────────────────────────────────────────────────────────

install_links() {
    local current_section=""
    while IFS='|' read -r section_name source target label; do
        # Skip comments and empty lines
        [[ "$section_name" =~ ^[[:space:]]*# ]] && continue
        [[ -z "$section_name" ]] && continue

        # Trim whitespace
        section_name="${section_name## }"; section_name="${section_name%% }"
        source="${source## }"; source="${source%% }"
        target="${target## }"; target="${target%% }"
        label="${label## }"; label="${label%% }"

        # Print section header when it changes
        if [[ "$section_name" != "$current_section" ]]; then
            section "$section_name"
            current_section="$section_name"
        fi

        backup_and_link "$DOTFILES_DIR/$source" "$HOME/$target" "$label"
    done < "$DOTFILES_DIR/links.txt"
}

install_links

# ─────────────────────────────────────────────────────────────
# T3 Code isolated Antigravity config (mirrors skills & mcp_config.json, omits AGENTS.md)
# ─────────────────────────────────────────────────────────────

install_t3_antigravity_rules() {
    local t3_root="$HOME/.t3/userdata/providers/antigravity"
    [[ -d "$t3_root" ]] || return 0
    local config_dir started=false
    for config_dir in "$t3_root"/*/config; do
        [[ -d "$config_dir" ]] || continue
        if [[ "$started" == "false" ]]; then
            section "Antigravity (T3 Code)"
            started=true
        fi
        backup_and_link "$HOME/.gemini/config/AGENTS.md" "$config_dir/AGENTS.md" "T3 Antigravity AGENTS.md"
    done
}
install_t3_antigravity_rules

# ─────────────────────────────────────────────────────────────
# mise global config (copy, not symlink — trusted_config_paths must live in a
# real ~/.config/mise/config.toml for GUI git clients to honor project trust)
# ─────────────────────────────────────────────────────────────

install_mise_config() {
    section "Node"
    backup_and_copy "$DOTFILES_DIR/mise/global-config.toml" "$HOME/.config/mise/config.toml" ".config/mise/config.toml"
}
install_mise_config

# ─────────────────────────────────────────────────────────────
# Cursor global rules (copy with frontmatter, not symlink)
# ─────────────────────────────────────────────────────────────

install_cursor_global_rules() {
    local source="$DOTFILES_DIR/agents/.build/cursor/GLOBAL.md"
    local target="$HOME/.cursor/rules/global.mdc"
    mkdir -p "$(dirname "$target")"
    {
        echo "---"
        echo "alwaysApply: true"
        echo "---"
        echo ""
        cat "$source"
    } > "$target"
    success_dim ".cursor/rules/global.mdc" "(copied)"
}
install_cursor_global_rules

# Cursor CLI and Devin write auth, model, and permissions into their live config
# files, so those cannot be symlinks into this (public) repo. Merge the named
# durable key from the tracked template; leave machine-local fields alone.
merge_json_config() {
    local source="$DOTFILES_DIR/$1"
    local target="$HOME/$2"
    local key="$3"
    mkdir -p "$(dirname "$target")"
    if [[ -L "$target" ]]; then
        rm "$target"
    fi
    python3 - "$source" "$target" "$key" <<'PY'
import json
import pathlib
import sys

template_path = pathlib.Path(sys.argv[1])
live_path = pathlib.Path(sys.argv[2])
template = json.loads(template_path.read_text())
live = json.loads(live_path.read_text()) if live_path.exists() else dict(template)
live.setdefault(sys.argv[3], {}).update(template[sys.argv[3]])
live_path.write_text(json.dumps(live, indent=2) + "\n")
PY
    success_dim "$2" "($key merged)"
}
merge_json_config cursor/cli-config.json .cursor/cli-config.json attribution
merge_json_config devin/config.json .config/devin/config.json read_config_from

# ─────────────────────────────────────────────────────────────
# Skills
# ─────────────────────────────────────────────────────────────

section "Skills"

install_skills() {
    local personal_skills="$DOTFILES_DIR/agents/skills"
    local external_skills="$DOTFILES_DIR/.agents/skills"
    local local_skills="$DOTFILES_DIR/agents/skills.local"
    local target_names=(claude codex cursor antigravity)
    local target_dirs=(
        "$HOME/.claude/skills"
        "$HOME/.codex/skills"
        "$HOME/.cursor/skills"
        "$HOME/.gemini/config/skills"
    )

    local skills=()
    mkdir -p "$local_skills"
    for skill in "$personal_skills"/*/; do
        [[ -d "$skill" ]] && skills+=("personal:$(basename "$skill")")
    done
    for skill in "$external_skills"/*/; do
        [[ -d "$skill" ]] && skills+=("external:$(basename "$skill")")
    done
    for skill in "$local_skills"/*/; do
        [[ -d "$skill" ]] && skills+=("local:$(basename "$skill")")
    done

    # Prepare target directories
    for target_dir in "${target_dirs[@]}"; do
        if [[ -L "$target_dir" ]]; then
            rm "$target_dir"
        fi
        mkdir -p "$target_dir"
    done

    local check="${GREEN}✓${RESET}"
    local omitted="${DIM}-${RESET}"
    local max_w=5
    for skill_entry in "${skills[@]}"; do
        local name="${skill_entry#*:}"
        (( ${#name} > max_w )) && max_w=${#name}
    done
    printf "  %-${max_w}s  type  claude  codex  cursor  antigravity\n" "skill"

    # Sync each skill to all targets, printing status as we go
    for skill_entry in "${skills[@]}"; do
        local skill_type="${skill_entry%%:*}"
        local skill_name="${skill_entry#*:}"
        local statuses=()
        for index in "${!target_names[@]}"; do
            local target_name="${target_names[$index]}"
            local target_dir="${target_dirs[$index]}"
            local skill_target="$target_dir/$skill_name"
            local built_skill="$DOTFILES_DIR/agents/.build/$target_name/skills/$skill_name"
            local exclusions="$DOTFILES_DIR/agents/.build/$target_name/excluded-skills.txt"
            if [[ -d "$built_skill" ]]; then
                if [[ -L "$skill_target" ]]; then
                    rm "$skill_target"
                fi
                mkdir -p "$skill_target"
                rsync -a --delete "$built_skill/" "$skill_target/"
                statuses+=("$check")
            elif grep -Fxq "$skill_name" "$exclusions"; then
                rm -rf "$skill_target"
                statuses+=("$omitted")
            else
                statuses+=("$omitted")
            fi
        done

        local type_label="${DIM}[P]${RESET}"
        [[ "$skill_type" == "external" ]] && type_label="${DIM}[E]${RESET}"
        [[ "$skill_type" == "local" ]] && type_label="${DIM}[L]${RESET}"
        printf "  %-${max_w}s  %b   %b       %b      %b       %b\n" "$skill_name" "$type_label" "${statuses[@]}"
    done
}

install_skills

# ─────────────────────────────────────────────────────────────
# Local files (create from template if missing)
# ─────────────────────────────────────────────────────────────

section "Local"

create_from_template() {
    local target="$1"
    local template="$2"
    local label="$3"

    # Remove broken symlinks
    if [[ -L "$target" ]]; then
        rm "$target"
    fi

    if [[ ! -e "$target" ]]; then
        mkdir -p "$(dirname "$target")"
        if [[ -f "$template" ]]; then
            cat "$template" > "$target"
            success_dim "$label" "(created)"
        else
            warn "$label template not found"
            return 1
        fi
    else
        success_dim "$label" "(exists)"
    fi
}

# Secrets file (sourced by .zprofile for API keys)
create_from_template "$HOME/.secrets" "$DOTFILES_DIR/local/secrets.template" ".secrets"

# Local environment file (sourced by .zprofile)
create_from_template "$HOME/.local/bin/env" "$DOTFILES_DIR/local/env.template" ".local/bin/env"

# ─────────────────────────────────────────────────────────────
# Cleanup old backups (keep last 10)
# ─────────────────────────────────────────────────────────────

cleanup_old_backups() {
    local backup_root="$HOME/.dotfiles-backup"
    local keep=10
    local count=$(ls -1d "$backup_root"/*/ 2>/dev/null | wc -l | tr -d ' ')
    if [[ "$count" -gt "$keep" ]]; then
        local to_delete=$((count - keep))
        ls -1d "$backup_root"/*/ | head -n "$to_delete" | xargs rm -rf
    fi
}

cleanup_old_backups

# ─────────────────────────────────────────────────────────────
# MCP servers (Claude Code — user scope)
# ─────────────────────────────────────────────────────────────

install_claude_mcp_servers() {
    section "MCP Servers (Claude Code)"
    if ! command -v claude >/dev/null 2>&1; then
        warn "claude CLI not found, skipping MCP setup"
        return
    fi

    local http_servers=(
        "linear|https://mcp.linear.app/mcp"
        "sentry|https://mcp.sentry.dev/mcp"
        "figma|http://127.0.0.1:3845/mcp"
    )

    for entry in "${http_servers[@]}"; do
        local name="${entry%%|*}"
        local url="${entry#*|}"
        claude mcp add --scope user --transport http "$name" "$url" &>/dev/null || true
        success "$name"
    done

    claude mcp add --scope user --transport http devin https://mcp.devin.ai/mcp --header "Authorization: Bearer \${DEVIN_API_KEY}" --header "X-Org-Id: \${DEVIN_ORG_ID}" &>/dev/null || true
    success "devin"

    # stdio-based MCP servers
    claude mcp add --scope user chrome-devtools -- npx -y chrome-devtools-mcp@latest --autoConnect &>/dev/null || true
    success "chrome-devtools"
}

install_claude_mcp_servers

# ─────────────────────────────────────────────────────────────
# Repo-local setup (git hooks, etc.)
# ─────────────────────────────────────────────────────────────

"$DOTFILES_DIR/setup.sh"

# ─────────────────────────────────────────────────────────────
# Done
# ─────────────────────────────────────────────────────────────

echo ""
if [[ "$BACKUP_CREATED" == "true" ]]; then
    printf "${GREEN}✓ Done!${RESET} ${DIM}Backups saved to: $BACKUP_DIR${RESET}\n"
else
    printf "${GREEN}✓ Done!${RESET}\n"
fi

# Remind about manual steps that require sudo
if [[ ! -f /etc/paths.d/mise ]]; then
    echo ""
    printf "${YELLOW}Manual step needed:${RESET}\n"
    printf "  Add mise shims to system PATH (needed for GUI apps like Cursor to find mise-managed tools):\n"
    printf "  ${BOLD}echo \"\$HOME/.local/share/mise/shims\" | sudo tee /etc/paths.d/mise${RESET}\n"
fi
