#!/bin/bash

# Default to sample/auth.log if no argument is provided
LOG_FILE="${1:-samples/auth.log}"
THRESHOLD=5

# Validate input file
if [[ ! -f "$LOG_FILE" || ! -r "$LOG_FILE" ]]; then
    echo "Error: File '$LOG_FILE' does not exist or is not readable." >&2
    exit 1
fi

echo "=========================================="
echo "      Authentication Log Analyzer "
echo "=========================================="
echo ""

echo "Log file: $LOG_FILE"
echo ""

# 1. Overall Counts
TOTAL_LINES=$(wc -l < "$LOG_FILE")
SUCCESS_COUNT=$(grep -c "Accepted password" "$LOG_FILE")
FAILED_COUNT=$(grep -c "Failed password" "$LOG_FILE")

echo "Total events: $TOTAL_LINES"
echo "Successful logins: $SUCCESS_COUNT"
echo "Failed logins: $FAILED_COUNT"
echo ""

# 2. Failed Login IPs
echo " - - - Failed attempts by source IP - - - "
echo ""

FAILED_IPS=$(grep "Failed password" "$LOG_FILE" \
    | cut -d " " -f 10 \
    | sort | uniq -c | sort -nr)

echo "$FAILED_IPS"
echo ""

# 3. Failed Users Attempts
echo " - - - Failed attempts by usernames - - - "
echo ""
grep "Failed password" "$LOG_FILE" \
    | cut -d " " -f 8 \
    | sort | uniq -c | sort -nr
echo ""

# 4. Suspicious IP detection

echo " - - - Suspicious IP addresses - - - "
echo ""
echo "Detection threshold: $THRESHOLD failed attempts"
echo ""

SUSPICIOUS_IPS=$(echo "$FAILED_IPS" \
    | awk -v limit="$THRESHOLD" '$1 >= limit')

if [[ -z "$SUSPICIOUS_IPS" ]]; then
    echo "No suspicious IP addresses detected."
else
    echo "$SUSPICIOUS_IPS"
fi
echo ""


# 5. Successful logins from suspicious IPs

echo "--- Successful logins from suspicious IPs ---"
echo ""

FLAGGED_IPS=$(echo "$SUSPICIOUS_IPS" | awk '{print $2}')

if [[ -z "$FLAGGED_IPS" ]]; then
    echo "No suspicious IPs to investigate."
else
    for IP in $FLAGGED_IPS; do
        echo "IP: $IP"

        IP_SUCCESS_COUNT=$(awk -v ip="$IP" \
            '/Accepted password/ && $10 == ip' "$LOG_FILE" | wc -l)

        echo "Successful logins: $IP_SUCCESS_COUNT"

        if (( IP_SUCCESS_COUNT > 0 )); then
            echo "WARNING: Successful password login detected from suspicious IP."
        else
            echo "No successful authentication detected from suspicious IP."
        fi

        echo ""
    done
fi
