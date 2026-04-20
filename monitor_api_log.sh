#!/bin/bash
# =============================================================
# monitor_api_log.sh
# Purpose: Watch a live log file and alert on 5xx server errors
# Usage:   ./monitor_api_log.sh <logfile>
# Example: ./monitor_api_log.sh ../sample-logs/app_server.log
# Press Ctrl+C to stop monitoring
# =============================================================

LOG_FILE="${1:-/var/log/app/api.log}"
ALERT_THRESHOLD=3          # Alert after this many 5xx errors in the window
WINDOW_SECONDS=60          # Time window to count errors in
ERROR_COUNT=0
WINDOW_START=$(date +%s)

echo "🔍 Monitoring: $LOG_FILE"
echo "⚠️  Will alert if $ALERT_THRESHOLD+ server errors in ${WINDOW_SECONDS}s"
echo "Press Ctrl+C to stop."
echo "----------------------------------------------"

tail -f "$LOG_FILE" | while read -r line; do

    # Check for 5xx errors
    if echo "$line" | grep -qP 'status=(5[0-9]{2})'; then

        TIMESTAMP=$(echo "$line" | grep -oP '\[\K[^\]]+' | head -1)
        STATUS=$(echo "$line" | grep -oP 'status=\K[0-9]+')
        ENDPOINT=$(echo "$line" | grep -oP 'endpoint=\K\S+')
        MESSAGE=$(echo "$line" | grep -oP 'message="\K[^"]+')
        USER=$(echo "$line" | grep -oP 'user_id=\K\S+')

        echo ""
        echo "🚨 SERVER ERROR DETECTED"
        echo "   Time:     $TIMESTAMP"
        echo "   Status:   $STATUS"
        echo "   Endpoint: $ENDPOINT"
        echo "   User:     $USER"
        echo "   Message:  $MESSAGE"

        # Increment counter
        ERROR_COUNT=$((ERROR_COUNT + 1))
        NOW=$(date +%s)
        ELAPSED=$((NOW - WINDOW_START))

        # Reset counter if outside window
        if [[ $ELAPSED -gt $WINDOW_SECONDS ]]; then
            ERROR_COUNT=1
            WINDOW_START=$NOW
        fi

        # Alert if threshold exceeded
        if [[ $ERROR_COUNT -ge $ALERT_THRESHOLD ]]; then
            echo ""
            echo "🔴 INCIDENT ALERT: $ERROR_COUNT server errors in the last ${ELAPSED}s"
            echo "   ACTION REQUIRED: Check DB/infrastructure and notify engineering"
            echo ""
        fi
    fi

    # Show 4xx warnings (lighter)
    if echo "$line" | grep -qP 'status=(4[0-9]{2})'; then
        STATUS=$(echo "$line" | grep -oP 'status=\K[0-9]+')
        ENDPOINT=$(echo "$line" | grep -oP 'endpoint=\K\S+')
        echo "⚠️  Client Error $STATUS on $ENDPOINT"
    fi

done
