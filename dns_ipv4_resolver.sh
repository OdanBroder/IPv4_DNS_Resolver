#!/bin/bash

clear

echo "██████╗ ███╗   ██╗███████╗"
echo "██╔══██╗████╗  ██║██╔════╝"
echo "██║  ██║██╔██╗ ██║███████╗"
echo "██║  ██║██║╚██╗██║╚════██║"
echo "██████╔╝██║ ╚████║███████║"
echo "╚═════╝ ╚═╝  ╚═══╝╚══════╝"
echo "        IPv4 DNS Resolver"
echo "------------------------------------"
echo ""

# Check argument
if [ -z "$1" ]; then
    echo "Usage: $0 <input_file>"
    exit 1
fi

INPUT_FILE="$1"

if [ ! -f "$INPUT_FILE" ]; then
    echo "Error: File '$INPUT_FILE' not found"
    exit 1
fi

# Output files based on input filename
OUT_DOMAIN_IP="${INPUT_FILE}_OUT_DOMAIN_IP.txt"
OUT_IP_ONLY="${INPUT_FILE}_OUT_IP_ONLY.txt"

DNS_SERVERS=("8.8.8.8" "1.1.1.1" "9.9.9.9")

# Clear output
> "$OUT_DOMAIN_IP"
> "$OUT_IP_ONLY"

echo "[*] Input file: $INPUT_FILE"
echo "[*] Output domain:ip -> $OUT_DOMAIN_IP"
echo "[*] Output IPv4 list -> $OUT_IP_ONLY"
echo "[*] DNS servers: ${DNS_SERVERS[*]}"
echo ""

while read -r line; do

    [[ -z "$line" ]] && continue

    # Extract domain
    domain=$(echo "$line" | sed -E 's#https?://##; s#/.*##; s/:.*//')

    echo "[+] Resolving: $domain"

    for dns in "${DNS_SERVERS[@]}"; do

        ips=$(nslookup -vc "$domain" "$dns" 2>/dev/null \
        | awk '/^Address: / {print $2}' \
        | grep -E '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$')

        for ip in $ips; do
            echo "$domain:$ip" >> "$OUT_DOMAIN_IP"
            echo "$ip" >> "$OUT_IP_ONLY"
        done

    done

done < "$INPUT_FILE"

# Remove duplicates
sort -u "$OUT_DOMAIN_IP" -o "$OUT_DOMAIN_IP"
sort -u "$OUT_IP_ONLY" -o "$OUT_IP_ONLY"

echo ""
echo "------------------------------------"
echo "Scan completed ✔"
echo "Domain:IP -> $OUT_DOMAIN_IP"
echo "IPv4 list -> $OUT_IP_ONLY"
echo "------------------------------------"
