#!/bin/bash
# setup_env.sh — Auto-generate machine.config for BaiduBoat
#
# Usage:
#   bash setup_env.sh [intel|gnu]
#
# This script detects the CoLM root directory and creates
# the machine.config file required by create_newcase.

set -e

COMPILER="${1:-intel}"

# Detect CoLM root: this script is at .claude/skills/CoLM_skill_BaiduBoat/setup_env.sh
# CoLM root is 3 levels up at CoLM2024_RoughnessLength/
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_PROJECT_DIR="$(dirname "$(dirname "$(dirname "$SCRIPT_DIR")")")"
COLM_ROOT="${SKILL_PROJECT_DIR}/CoLM2024_RoughnessLength"

if [ ! -d "$COLM_ROOT" ]; then
    echo "ERROR: CoLM root not found at $COLM_ROOT"
    echo "Skill directory: $SCRIPT_DIR"
    echo "Expected CoLM root: $COLM_ROOT"
    exit 1
fi

SCRIPTS_DIR="$COLM_ROOT/run/scripts"
mkdir -p "$SCRIPTS_DIR"

# Determine Makeoptions file based on compiler choice
if [ "$COMPILER" = "intel" ]; then
    MAKE_OPT="Makeoptions.SYSU-BaiduBoat"
    echo "Using Intel compiler (Makeoptions.SYSU-BaiduBoat)"
elif [ "$COMPILER" = "gnu" ]; then
    MAKE_OPT="Makeoptions.SYSU-BaiduBoat.gnu"
    echo "Using GNU compiler (Makeoptions.SYSU-BaiduBoat.gnu)"
else
    echo "ERROR: Unknown compiler '$COMPILER'. Choose 'intel' or 'gnu'."
    exit 1
fi

# Verify Makeoptions file exists
if [ ! -f "$COLM_ROOT/include/$MAKE_OPT" ]; then
    echo "WARNING: Makeoptions file not found: $COLM_ROOT/include/$MAKE_OPT"
fi

# Write machine.config
cat > "$SCRIPTS_DIR/machine.config" << EOF
NProcesses_mksrf	672
NNodes_mksrf		14
NTasksPerNode_mksrf	48
Memory_mksrf		150G
Walltime_mksrf		24:00:00
Queue_mksrf		normal
NProcesses_mkini	48
NNodes_mkini		1
NTasksPerNode_mkini	48
Memory_mkini		150G
Walltime_mkini		24:00:00
Queue_mkini		normal
NProcesses_case		240
NNodes_case		5
NTasksPerNode_case	48
Memory_case		150G
Walltime_case		24:00:00
Queue_case		normal
Exe_command		mpirun
Exe_opt			-np
BatchSystem		LSF		!supported system: LSF; PBS; SLURM
ROOT			${COLM_ROOT}
RAWDATA			/share/home/dq013/zhwei/colm/data/CCoLMrawdata/
RUNTIME			/share/home/dq013/zhwei/colm/data/CoLMruntime/
MAKEOPTION		${MAKE_OPT}
FORCINGPATH		/share/home/dq013/zhwei/colm/data/CoLM_Forcing/
EOF

echo ""
echo "============================================"
echo " machine.config created successfully!"
echo " Location: $SCRIPTS_DIR/machine.config"
echo "============================================"
echo ""
echo "Configuration:"
echo "  ROOT:        $COLM_ROOT"
echo "  COMPILER:    $COMPILER ($MAKE_OPT)"
echo "  BATCH:       LSF"
echo "  RAWDATA:     /share/home/dq013/zhwei/colm/data/CCoLMrawdata/"
echo "  RUNTIME:     /share/home/dq013/zhwei/colm/data/CoLMruntime/"
echo "  FORCINGPATH: /share/home/dq013/zhwei/colm/data/CoLM_Forcing/"
echo ""

# Verify key data paths exist
echo "Verifying data paths..."
for path in "/share/home/dq013/zhwei/colm/data/CCoLMrawdata/" \
            "/share/home/dq013/zhwei/colm/data/CoLMruntime/" \
            "/share/home/dq013/zhwei/colm/data/CoLM_Forcing/"; do
    if [ -d "$path" ]; then
        echo "  [OK] $path"
    else
        echo "  [WARN] $path — not accessible (may be OK if on compute node)"
    fi
done
echo ""
echo "Setup complete. Ready to run create_newcase."
