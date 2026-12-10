# Everything Homebrew installs on this Mac, in groups. brew bundle installs plain formulas
# such as go, node and uv before any go, npm or uv line, so a group can mix them.

# --- Taps ---
tap "aaronkwhite/tap"
tap "argoproj/tap"
tap "deepanshumishraa/tap"
tap "fluxcd/tap"
tap "getsentry/tools", trusted: { formulae: ["sentry"] }
tap "meta/fb", "https://github.com/meta/homebrew-fb.git", trusted: { formulae: ["idb-companion"] }
tap "oven-sh/bun"
tap "pgrundev/tap"
tap "rawnly/amber", "https://github.com/rawnly/amber", trusted: { formulae: ["amber-rex"] }
tap "skyhook-io/tap"
tap "terraform-linters/tap"

# --- Terminal ---
brew "powerlevel10k"            # zsh prompt
brew "zsh-autosuggestions"      # suggests the rest of a command from history
brew "zsh-syntax-highlighting"  # colors the command line as you type
brew "zsh-you-should-use"       # shows the alias when you type a command that has one
brew "fzf-tab"                  # Tab completion opens an fzf list
brew "direnv"                   # loads a folder's .envrc when you cd into it
brew "zoxide"                   # z: cd to folders you use often
brew "fzf"                      # fuzzy finder
brew "bat"                      # cat with syntax highlighting
brew "fd"                       # find, faster and simpler
brew "ripgrep"                  # rg: grep, faster
brew "tree"                     # prints a folder as a tree
brew "ncdu"                     # disk usage browser
brew "btop"                     # resource monitor
brew "watch"                    # reruns a command every few seconds
brew "tmux"                     # terminal multiplexer
brew "slides"                   # slides from a Markdown file, in the terminal
brew "shellcheck"               # lints shell scripts
brew "rtk"                      # shortens command output for coding agents
brew "chezmoi"                  # manages this repo's dotfiles
brew "mise"                     # runtime version manager
cask "font-hack-nerd-font"      # Hack font with Nerd Font icons

# --- Rex ---
brew "deepanshumishraa/tap/leaf", trusted: true  # reader, diff review and browser panes
brew "rawnly/amber/amber-rex"                    # plugin manager
brew "zig"                                       # builds neorex (~/.config/rex/update.sh)

# --- Neovim ---
brew "neovim"
brew "tree-sitter-cli"    # builds the tree-sitter parsers
brew "lua-language-server"
brew "yaml-language-server"
brew "markdownlint-cli2"  # Markdown linter
uv "pylatexenc"           # LaTeX to Unicode, for render-markdown.nvim

# --- Git and GitHub ---
brew "gh"               # GitHub CLI
brew "lazygit"          # git TUI
brew "git-delta"        # delta: diff pager
brew "difftastic"       # difft: diff that understands syntax
brew "git-lfs"          # large files
brew "git-filter-repo"  # rewrites history
brew "lefthook"         # git hooks manager
brew "pre-commit"       # git hooks from .pre-commit-config.yaml
brew "commitizen"       # cz: conventional commit messages
brew "act"              # runs GitHub Actions locally
brew "actionlint"       # checks GitHub Actions workflows

# --- Go ---
brew "go"
brew "gopls"          # language server
brew "golangci-lint"  # runs many linters
brew "staticcheck"    # linter
brew "govulncheck"    # known vulnerabilities in your dependencies
brew "gofumpt"        # stricter gofmt
brew "goimports"      # gofmt that also fixes imports
brew "golines"        # breaks long lines
brew "gomodifytags"   # edits struct tags
brew "gotests"        # generates table tests
brew "gotestsum"      # go test with readable output
brew "richgo"         # go test with colors
brew "delve"          # dlv: debugger
brew "go-air"         # air: rebuilds and restarts on save
brew "cobra-cli"      # scaffolds cobra CLIs
brew "goreleaser"     # builds and publishes releases
brew "goose"          # database migrations
brew "sqlc"           # Go code from SQL queries
brew "templ"          # HTML templates compiled to Go
brew "protoc-gen-go"  # Go code from .proto files
brew "grpcurl"        # curl for gRPC
brew "go-task"        # task: runs Taskfile.yml

# --- Go: tools with no Homebrew formula ---
go "go.uber.org/mock/mockgen"                                  # mocks from interfaces
go "google.golang.org/grpc/cmd/protoc-gen-go-grpc"             # gRPC code from .proto files
go "github.com/oapi-codegen/oapi-codegen/v2/cmd/oapi-codegen"  # Go code from an OpenAPI spec
go "github.com/abice/go-enum"                                  # enums from comments
go "github.com/onsi/ginkgo/v2/ginkgo"                          # BDD test runner
go "golang.org/x/perf/cmd/benchstat"                           # compares benchmark results
go "golang.org/x/tools/cmd/callgraph"                          # prints a call graph
go "golang.org/x/tools/cmd/deadcode"                           # finds unreachable functions
go "golang.org/x/tools/cmd/gonew"                              # starts a module from a template
go "github.com/google/go-licenses"                             # licenses of your dependencies
go "github.com/davidrjenni/reftools/cmd/fillswitch"            # fills in switch cases (go.nvim)
go "github.com/koron/iferr"                                    # writes if err != nil blocks (go.nvim)
go "github.com/josharian/impl"                                 # method stubs for an interface (go.nvim)
go "github.com/abenz1267/gomvp"                                # moves a package and fixes imports (go.nvim)
go "github.com/tmc/json-to-struct"                             # Go struct from JSON (go.nvim)
go "github.com/twpayne/go-jsonstruct/v3/cmd/gojsonstruct"      # Go struct from JSON

# --- Rust ---
brew "cargo-audit"   # known vulnerabilities in Cargo.lock
brew "cargo-fuzz"    # fuzzing
brew "cargo-geiger"  # finds unsafe code in a crate and its dependencies

# --- JavaScript and TypeScript ---
brew "node"
brew "node@22"    # Node 22 LTS, keg-only
brew "nvm"        # switches Node versions (loaded in .zshrc)
brew "deno"
brew "oven-sh/bun/bun", trusted: true
brew "pnpm"
brew "yarn"
npm "typescript"
npm "typescript-language-server"
npm "playwright"  # browser automation

# --- Python ---
brew "python@3.14"
brew "pyenv"   # Python versions (lazy-loaded in .zshrc)
brew "uv"      # packages, tools and virtualenvs
brew "pipx"    # installs Python CLIs in their own env
npm "pyright"  # language server

# --- iOS and macOS development ---
brew "ruby", link: false       # for cocoapods
brew "cocoapods"               # pod
brew "swiftformat"
brew "swiftlint"
brew "xcode-build-server"      # lets sourcekit-lsp build Xcode projects
brew "libimobiledevice"        # talks to iPhones over USB
brew "meta/fb/idb-companion"   # simulator side of idb
uv "fb-idb"                    # idb client
uv "pymobiledevice3"           # iPhone tools in Python
npm "appium"                   # mobile app automation
brew "openjdk@21", link: true  # Java 21

# --- Kubernetes management ---
brew "kubernetes-cli"                                     # kubectl
brew "kubectx"                                            # switches contexts and namespaces
brew "k9s"                                                # cluster TUI
brew "stern"                                              # tails logs from many pods
brew "popeye"                                             # finds misconfigured resources
brew "kubescape"                                          # security scan against NSA/CISA guidance
brew "k8sgpt"                                             # explains cluster problems with an LLM
brew "skyhook-io/tap/radar", trusted: true                # topology, traffic and Helm releases
brew "argocd"
brew "argoproj/tap/kubectl-argo-rollouts", trusted: true  # Argo Rollouts kubectl plugin
brew "fluxcd/tap/flux", trusted: true
brew "istioctl"
brew "talosctl"                                           # Talos Linux nodes
brew "eksctl"                                             # EKS clusters
brew "minikube"                                           # local cluster
brew "kind"                                               # local cluster in Docker

# --- Kubernetes development ---
brew "helm"
brew "helm-ls"         # Helm language server
brew "helm-docs"       # README from a chart's values
brew "chart-testing"   # ct: lints and tests charts
brew "yamale"          # YAML schema check, which ct uses
brew "chart-releaser"  # cr: publishes charts to GitHub Pages
brew "kustomize"
brew "kubebuilder"     # operator scaffolding
brew "operator-sdk"    # operator scaffolding
brew "ko"              # builds Go apps into images

# --- Containers and images ---
brew "container"  # Apple's Linux containers
brew "crane"      # works with images in a registry
brew "skopeo"     # copies and inspects images

# --- Platform (IaC) development ---
brew "tfenv"                                        # Terraform versions
brew "tgenv"                                        # Terragrunt versions
brew "opentofu"                                     # tofu
brew "terramate"                                    # Terraform stacks
brew "terraform-ls"                                 # language server
brew "terraform-docs"                               # README from a module
cask "terraform-linters/tap/tflint", trusted: true  # linter
brew "tfsec"                                        # security scanner
brew "checkov"                                      # security scanner for IaC
brew "pulumi"
brew "ansible"
brew "ansible-lint"

# --- Cloud ---
brew "awscli"                                        # aws
brew "aws-sam-cli"                                   # sam: serverless apps
brew "aws-nuke"                                      # deletes everything in an AWS account
cask "session-manager-plugin"                        # aws ssm start-session (a .pkg: asks for the password)
cask "gcloud-cli"                                    # gcloud; the gcloud script installs its components
brew "cloud-sql-proxy"
brew "steampipe"                                     # SQL queries over cloud APIs
brew "doppler"                                       # secrets
npm "wrangler"                                       # Cloudflare Workers
npm "firebase-tools"                                 # firebase
brew "getsentry/tools/sentry-cli@3", link: true, trusted: true
brew "getsentry/tools/sentry-wizard", trusted: true  # adds Sentry to a project

# --- Databases ---
brew "libpq"                               # psql, without the server
brew "pgrundev/tap/pgbot", trusted: true   # Postgres observability inside the database
brew "pgrundev/tap/pgterm", trusted: true  # TUI for many Postgres databases
brew "mongosh"
brew "redis"
cask "clickhouse"

# --- General: JSON, YAML and APIs ---
brew "jq"                   # JSON
brew "yq"                   # YAML, JSON, XML, CSV
brew "yamllint"
brew "gawk"                 # GNU awk
brew "oasdiff"              # breaking changes between two OpenAPI specs
npm "@stoplight/prism-cli"  # mock server from an OpenAPI spec

# --- Security ---
brew "gitleaks"    # secrets in git repos
brew "trufflehog"  # secrets, verified against the service
brew "trivy"       # vulnerabilities in images, files and repos
brew "grype"       # vulnerabilities in images and files
brew "semgrep"     # static analysis
brew "nuclei"      # template-based scanner
brew "nikto"       # web server scanner
brew "sqlmap"      # SQL injection testing
brew "gnupg"       # gpg
brew "age"         # file encryption
brew "sops"        # encrypted config files
brew "minisign"    # signs and verifies files
brew "mkcert"      # local HTTPS certificates
brew "nss"         # certutil, for mkcert in Firefox

# --- Documents, diagrams and media ---
brew "pandoc"                  # converts between document formats
brew "tectonic"                # LaTeX
brew "d2"                      # diagrams from text
brew "graphviz"                # dot
npm "@mermaid-js/mermaid-cli"  # mmdc: Mermaid diagrams
cask "drawio"
cask "excalidrawz"             # Excalidraw app
brew "poppler"                 # PDF tools: pdftotext, pdfinfo
brew "ghostscript"             # gs
cargo "pdf-inspector"          # pdf2md, detect-pdf
brew "imagemagick"             # magick
brew "ffmpeg"
brew "yt-dlp"                  # downloads video and audio
uv "openai-whisper"            # speech to text

# --- Network ---
brew "wget"
brew "mtr"            # traceroute and ping together
brew "telnet"
brew "sshpass"        # SSH with a password from a script
brew "rclone"         # syncs with cloud storage
brew "ntfy"           # push notifications to your phone
cask "tailscale-app"  # Tailscale

# --- macOS ---
brew "duti"      # sets the default app for a file type
brew "cliclick"  # clicks and types from a script
cask "google-drive"

# --- Agents and MCP servers ---
brew "aaronkwhite/tap/lin", trusted: true            # Linear CLI
uv "claude-swap[menubar]"                            # switches between Claude Code accounts
npm "@agentclientprotocol/claude-agent-acp"          # Claude Code over ACP, for codecompanion.nvim
npm "@colbymchenry/codegraph"                        # code graph for agents
go "github.com/SigNoz/signoz-mcp-server/cmd/server"  # SigNoz MCP server (linked as signoz-mcp-server)
npm "n8n-mcp"                                        # n8n
npm "mcp-google-workspace"                           # Drive, Sheets, Gmail, Calendar
npm "grok-bot-cli"                                   # Grok Bot agents and groups

# --- Libraries ---
brew "expat"  # XML parser
