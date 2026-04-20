#!/bin/bash
# =============================================================
# parse_errors.sh
# Purpose: Extract, count, and summarise errors from a log file
# Usage:   ./parse_errors.sh <logfile>
# Example: ./parse_errors.sh ../sample-logs/app_server.log
# =============================================================

LOG_FILE="${1}"

# Validate input
if [[ -z "$LOG_FILE" ]]; then
    echo "Usage: $0 <logfile>"
    echo "Example: $0 ../sample-logs/app_server.log"
    exit 1
fi

if [[ ! -f "$LOG_FILE" ]]; then
    echo "Error: File '$LOG_FILE' not found."
    exit 1
fi

echo "=============================================="
echo " Log Error Analysis Report"
echo " File: $LOG_FILE"
echo " Generated: $(date)"
echo "=============================================="
echo ""

# Total lines
TOTAL=$(wc -l < "$LOG_FILE")
echo "📄 Total log entries: $TOTAL"
echo ""

# Count by log level
echo "--- Log Level Breakdown ---"
for level in INFO WARN ERROR DEBUG; do
    count=$(grep -c "\b$level\b" "$LOG_FILE" 2>/dev/null || echo 0)
    echo "  $level: $count"
done
echo ""

# HTTP status code breakdown (if API log format)
echo "--- HTTP Status Code Breakdown ---"
grep -oP 'status=\K[0-9]+' "$LOG_FILE" 2>/dev/null | sort | uniq -c | sort -rn | while read count code; do
    echo "  $code: $count occurrences"
done
echo ""

# Top 5 error messages
echo "--- Top 5 Error Messages ---"
grep "ERROR" "$LOG_FILE" 2>/dev/null | grep -oP 'message="\K[^"]+' | sort | uniq -c | sort -rn | head -5 | while read count msg; do
    echo "  ($count) $msg"
done
echo ""

# Slow responses (> 3000ms)
echo "--- Slow Responses (> 3000ms) ---"
SLOW=$(awk -F'response_ms=' '{if (NF>1 && $2+0 > 3000) print $0}' "$LOG_FILE" | wc -l)
echo "  Total slow responses: $SLOW"
if [[ $SLOW -gt 0 ]]; then
    echo "  Slowest entries:"
    awk -F'response_ms=' '{if (NF>1 && $2+0 > 3000) print $2+0, $0}' "$LOG_FILE" | sort -rn | head -3 | awk '{$1=""; print "   " $0}'
fi
echo ""

# Most affected endpoints
echo "--- Most Affected Endpoints (Errors Only) ---"
grep "ERROR\|WARN" "$LOG_FILE" | grep -oP 'endpoint=\K\S+' | sort | uniq -c | sort -rn | head -5 | while read count endpoint; do
    echo "  $endpoint: $count errors"
done
echo ""

echo "=============================================="
echo " End of Report"
echo "=============================================="
