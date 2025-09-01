#!/bin/bash

# Mirror Optimizer
# Version: 0.1.0
# Author: https://github.com/MrAryanDev
# Telegram: https://t.me/MrAryanDevChan

# ========================================
# Terminal
# ========================================

# ANSI Colors
N="\033[0m"
B="\033[1;34m"
W="\033[1;37m"
P="\033[1;35m"
LB="\033[1;36m"
R='\033[0;31m'
G='\033[0;32m'
Y='\033[0;33m'
C='\033[0;36m'
D='\033[0;90m'

header() {
    echo -e "${B}+===================================+${N}"
    echo -e "${B}|${N}         ${W}Mirror Optimizer${N}          ${B}|${N}"
    echo -e "${B}|${N}                                   ${B}|${N}"
    echo -e "${B}|${N}          ${W}Version:${N} ${W}0.1.0${N}           ${B}|${N}"
    echo -e "${B}|${N}                                   ${B}|${N}"
    echo -e "${B}|${N}        ${P}███╗   ███╗ ██████╗${N}        ${B}|${N}"
    echo -e "${B}|${N}        ${P}████╗ ████║██╔═══██╗${N}       ${B}|${N}"
    echo -e "${B}|${N}        ${P}██╔████╔██║██║   ██║${N}       ${B}|${N}"
    echo -e "${B}|${N}        ${P}██║╚██╔╝██║██║   ██║${N}       ${B}|${N}"
    echo -e "${B}|${N}        ${P}██║ ╚═╝ ██║╚██████╔╝${N}       ${B}|${N}"
    echo -e "${B}|${N}        ${P}╚═╝     ╚═╝ ╚═════╝${N}        ${B}|${N}"
    echo -e "${B}|${N}                                   ${B}|${N}"
    echo -e "${B}|${N}   ${W}Author:${N} ${LB}https://github.com/MrAryanDev${N}   ${B}|${N}"
    echo -e "${B}|${N}   ${W}Telegram:${N} ${LB}https://t.me/MrAryanDevChan${N}   ${B}|${N}"
    echo -e "${B}+===================================+${N}"
}


# ========================================
# Main Code
# ========================================
declare -a MIRROR_LIST




test_speed() {
    local url="$1"
    local total_kb=0
    local count=0

    for i in {1..10}; do
        local result=$(wget --timeout=5 --tries=1 -O /dev/null "$url" 2>&1 | grep -o '[0-9.]* [KM]B/s' | tail -1)
        if [[ -z $result ]]; then
            continue
        fi

        if [[ $result == *K* ]]; then
            # Value already in KB/s (may be decimal) -> accumulate in KB
            local kb=$(echo "$result" | sed 's/ KB\/s//')
            total_kb=$(echo "scale=0; $total_kb + $kb" | bc)
            count=$((count + 1))
        elif [[ $result == *M* ]]; then
            # Convert MB/s to KB/s and accumulate
            local mb=$(echo "$result" | sed 's/ MB\/s//')
            local kb=$(echo "scale=0; $mb * 1024" | bc)
            total_kb=$(echo "scale=0; $total_kb + $kb" | bc)
            count=$((count + 1))
        fi
    done

    if [[ $count -eq 0 ]]; then
        echo "0"
    else
        # Average in KB/s, integer like original MB path behavior
        local avg=$(echo "scale=0; $total_kb / $count" | bc)
        echo "$avg"
    fi
}

check_mirror_release() {
    local mirror_url="$1"
    local release_url="${mirror_url}/dists/jammy/Release"
    local release_info=$(curl --max-time 3 -s "$release_url" 2>/dev/null | grep "Date:" | head -1)

    if [ -n "$release_info" ]; then
        echo "$release_info"
    else
        echo "No Release"
    fi
}

test_mirrors() {
    echo -e "\n${W}IRANIAN UBUNTU MIRROR ANALYSIS${N}"
    echo -e "+================================================================+"

    local mirrors=(
        "https://archive.ubuntu.mirrors.zagrio.net/ubuntu"
        "https://mirror.iranserver.com/ubuntu"
        "https://ubuntu-mirror.kimiahost.com/ubuntu"
        "https://ubuntu.avinahost.com/ubuntu"
        "https://ubuntu.mobinhost.com/ubuntu"
        "https://ubuntu.pishgaman.net/ubuntu"
        "https://ir.ubuntu.sindad.cloud/ubuntu"
        "http://mirror.aminidc.com/ubuntu"
        "https://mirror.arvancloud.ir/ubuntu"
        "https://mirrors.pardisco.co/ubuntu"
        "https://archive.ubuntu.petiak.ir/ubuntu"
        "https://linuxmirrors.ir/ubuntu"
        "https://ubuntu.pars.host"
        "https://ubuntu.parsvds.com/ubuntu"
        "http://mirror.faraso.org/ubuntu"
        "https://mirrors.ubuntu.dimit.cloud"
        "http://repo.iut.ac.ir/repo/Ubuntu"
        "https://ir.archive.ubuntu.com/ubuntu"
    )

    local mirror_names=(
        "Zagrio WebHosting"
        "Iranserver"
        "KimiaHost"
        "Avina Host"
        "Mobinhost"
        "Pishgaman"
        "Sindad LLC"
        "Amin IDC"
        "ArvanCloud"
        "Pardis Co."
        "Petiak"
        "LinuxMirrors.ir"
        "Pars.host"
        "ParsvDS"
        "Faraso"
        "Dimit Network"
        "IUT University"
        "Official Iran Archive"
    )

    echo
    echo -e "${Y}Phase 1: Checking mirror availability and release dates${N}"

    local temp_file="/tmp/mirror_availability_$$"

    for i in "${!mirrors[@]}"; do
        local mirror="${mirrors[$i]}"
        local name="${mirror_names[$i]}"

        (
            local release_info=$(check_mirror_release "$mirror")
            echo "$i|$mirror|$name|$release_info"
        ) >> "$temp_file" &
    done

    wait

    local working_mirrors=()
    local working_names=()
    local working_count=0
    local failed_count=0

    while IFS='|' read -r index mirror name release_info; do
        if [[ "$release_info" == "No Release" ]] || [[ -z "$release_info" ]]; then
            failed_count=$((failed_count + 1))
        else
            working_count=$((working_count + 1))
            working_mirrors+=("$mirror")
            working_names+=("$name")
        fi
    done < <(sort -t'|' -k1 -n "$temp_file")

    rm -f "$temp_file"

    echo -e "\n${G}Phase 1 Complete:${N} ${G}$working_count available${N}, ${R}$failed_count unavailable${N}"

    if [ ${#working_mirrors[@]} -eq 0 ]; then
        echo -e "\n${R}[X] No working mirrors found. Please check your internet connection.${N}"
        return 1
    fi

    echo -e "\n${Y}Phase 2: Testing speed of available mirrors${N}"

    local temp_speed_file="/tmp/mirror_speeds_$$"
    MIRROR_LIST=()

    for i in "${!working_mirrors[@]}"; do
        local mirror="${working_mirrors[$i]}"
        local name="${working_names[$i]}"

        (
            local speed=$(test_speed "$mirror")
            local release_info=$(check_mirror_release "$mirror")
            echo "$speed|$mirror|$name|$release_info"
        ) >> "$temp_speed_file" &
    done

    wait

    local speed_working_count=0
    while IFS='|' read -r speed mirror name release_info; do
        if [[ "$speed" != "0" ]]; then
            speed_working_count=$((speed_working_count + 1))
            MIRROR_LIST+=("$speed|$mirror|$name|$release_info")
        fi
    done < "$temp_speed_file"

    rm -f "$temp_speed_file"

    echo -e "\n${G}Phase 2 Complete:${N} ${G}$speed_working_count mirrors with speed data${N}"

    if [ ${#MIRROR_LIST[@]} -eq 0 ]; then
        echo -e "\n${R}[X] No mirrors passed speed test${N}"
        return 1
    fi

    IFS=$'\n' MIRROR_LIST=($(printf '%s\n' "${MIRROR_LIST[@]}" | sort -t'|' -k1 -nr))

    echo -e "\n${Y}MIRROR ANALYSIS RESULTS${N} (Working Mirrors Only - Sorted by Speed)"

    # Define column widths
    local col_rank=4
    local col_speed=12
    local col_name=28
    local col_date=35

    # Print header
    printf "+%-${col_rank}s+%-${col_speed}s+%-${col_name}s+%-${col_date}s+\n" \
        "$(printf '%*s' $col_rank '' | tr ' ' '-')" \
        "$(printf '%*s' $col_speed '' | tr ' ' '-')" \
        "$(printf '%*s' $col_name '' | tr ' ' '-')" \
        "$(printf '%*s' $col_date '' | tr ' ' '-')"

    printf "| %-$((col_rank-2))s | %-$((col_speed-2))s | %-$((col_name-2))s | %-$((col_date-2))s |\n" \
        "#" "Speed" "Mirror Name" "Release Date"

    printf "+%-${col_rank}s+%-${col_speed}s+%-${col_name}s+%-${col_date}s+\n" \
        "$(printf '%*s' $col_rank '' | tr ' ' '-')" \
        "$(printf '%*s' $col_speed '' | tr ' ' '-')" \
        "$(printf '%*s' $col_name '' | tr ' ' '-')" \
        "$(printf '%*s' $col_date '' | tr ' ' '-')"

    local rank=1
    local best_mirror=""
    local best_name=""
    local best_speed=0

    for result in "${MIRROR_LIST[@]}"; do
        local speed=$(echo "$result" | cut -d'|' -f1)
        local mirror=$(echo "$result" | cut -d'|' -f2)
        local name=$(echo "$result" | cut -d'|' -f3)
        local release_info=$(echo "$result" | cut -d'|' -f4)

        if [ "$rank" -eq 1 ]; then
            best_mirror="$mirror"
            best_name="$name"
            best_speed="$speed"
        fi

        local mbps=$(echo "scale=1; $speed / 128" | bc)
        local speed_str="${mbps} Mb/s"
        local clean_date=$(echo "$release_info" | sed 's/Date: //')

        # Prepare colored components
        local rank_str="$rank"
        if [ "$rank" -eq 1 ]; then
            rank_str="${G}$rank${N}"
            speed_str="${G}$speed_str${N}"
        elif [ "$rank" -le 3 ]; then
            rank_str="${Y}$rank${N}"
            speed_str="${Y}$speed_str${N}"
        else
            rank_str="${D}$rank${N}"
            speed_str="${C}$speed_str${N}"
        fi

        # Truncate name and date if too long
        local truncated_name="${name:0:$((col_name-2))}"
        local truncated_date="${clean_date:0:$((col_date-2))}"

        # Print row with proper alignment
        printf "| "
        echo -ne "$rank_str"
        printf "%$((col_rank-2-${#rank}))s | " ""
        echo -ne "$speed_str"
        local speed_visual_len=$(echo -e "$speed_str" | sed 's/\x1B\[[0-9;]*[mK]//g' | wc -m | tr -d ' ')
        printf "%$((col_speed-1-speed_visual_len))s | " ""
        printf "%-$((col_name-2))s | " "$truncated_name"
        printf "%-$((col_date-2))s |\n" "$truncated_date"

        rank=$((rank + 1))
    done

    printf "+%-${col_rank}s+%-${col_speed}s+%-${col_name}s+%-${col_date}s+\n" \
        "$(printf '%*s' $col_rank '' | tr ' ' '-')" \
        "$(printf '%*s' $col_speed '' | tr ' ' '-')" \
        "$(printf '%*s' $col_name '' | tr ' ' '-')" \
        "$(printf '%*s' $col_date '' | tr ' ' '-')"

    if [ -n "$best_mirror" ]; then
        local best_mbps=$(echo "scale=1; $best_speed / 128" | bc)
        echo -e "\n${G}FASTEST MIRROR DETECTED${N}"
        echo -e "Mirror: ${W}$best_name${N}"
        echo -e "URL: ${C}$best_mirror${N}"
        echo -e "Speed: ${G}${best_mbps} Mb/s${N}"


        apply_mirror "$best_mirror" "$best_name"
    fi
}

apply_mirror() {
    local mirror_url="$1"
    local mirror_name="$2"

    echo -e "\n${C}Applying mirror: $mirror_name${N}"

    local version=$(lsb_release -sr 2>/dev/null | cut -d '.' -f 1)
    if [[ "$version" -ge 24 ]] 2>/dev/null; then
        sudo sed -i "s|URIs: https\?://[^ ]*|URIs: $mirror_url|g" /etc/apt/sources.list.d/ubuntu.sources 2>/dev/null
    else
        sudo sed -i "s|https\?://[^ ]*|$mirror_url|g" /etc/apt/sources.list 2>/dev/null
    fi

    echo -e "\n${C}Updating package index(it will take some time...)${N}"
    if sudo apt-get update >/dev/null 2>&1; then
        echo -e "\n${G}[+] Mirror configuration updated successfully${N}"
        echo -e "${G}[+] Active mirror: $mirror_name${N}"
    else
        echo -e "\n${R}[X] Failed to update package index${N}"
    fi
}
main() {
    header
    test_mirrors
}

check_deps() {
    command -v curl >/dev/null 2>&1 || apt-get install curl
    command -v wget >/dev/null 2>&1 || apt-get install wget
    command -v bc >/dev/null 2>&1 || apt-get install bc
}

check_deps
main
