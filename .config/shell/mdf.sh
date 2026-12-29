# helpers for dotfile management workflow
export MDF_GIT_DIR="$HOME/.mdf"
export MDF_WORK_TREE="$HOME"

mdf()    { git --git-dir="$MDF_GIT_DIR" --work-tree="$MDF_WORK_TREE" "$@"; }
mdfmod() { GIT_DIR="$MDF_GIT_DIR" GIT_WORK_TREE="$MDF_WORK_TREE" gitmod "$@"; }

