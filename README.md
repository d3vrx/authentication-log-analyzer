# Authentication Log Analyzer

A lightweight command-line security tool built with Bash to analyze Linux SSH authentication logs, detect suspicious login activity, and correlate failed authentication attempts with successful logins.

## Overview

This project demonstrates fundamental security operations, log analysis, detection engineering, and security automation skills relevant to SOC analysts.

The analyzer processes authentication logs and generates a readable report highlighting activity that may require further security investigation.

## Features

- Command-line log file input with a default sample dataset.
- Input file validation and error handling.
- Total, successful, and failed authentication event counts.
- Failed login aggregation by source IP and username.
- Threshold-based suspicious IP detection.
- Correlation of suspicious IPs with successful authentication events.
- Conditional security warnings.
- Empty-result handling.

## Technologies Used

- Linux (Ubuntu / WSL2)
- Bash scripting
- GNU command-line utilities: `grep`, `cut`, `sort`, `uniq`, `wc`, `awk`
- Git and GitHub

## Project Structure

```text
authentication-log-analyzer/
├── analyzer.sh
├── README.md
├── samples/
│   ├── auth.log
│   └── empty.log
└── reports/
    └── sample-report.txt
```

## Usage

Clone the repository:

```bash
git clone https://github.com/d3vrx/authentication-log-analyzer.git
cd authentication-log-analyzer
```

Analyze the default sample log:

```bash
bash analyzer.sh
```

Analyze a specified log file:

```bash
bash analyzer.sh samples/auth.log
```

Save an analysis report:

```bash
mkdir -p reports
bash analyzer.sh samples/auth.log | tee reports/sample-report.txt
```

## Detection Logic

The analyzer follows this workflow:

```text
Authentication Logs
        |
        v
Filter Authentication Events
        |
        v
Extract Source IPs and Usernames
        |
        v
Aggregate Failed Login Attempts
        |
        v
Apply Detection Threshold
        |
        v
Correlate Successful Logins
        |
        v
Generate Security Findings
```

A source IP is flagged when its failed login count meets or exceeds the configured threshold, which defaults to five attempts.

Flagged IPs are then checked for successful password authentication events within the same dataset.

## Sample Findings

The synthetic authentication dataset contains the following activity:

| Metric | Result |
|---|---:|
| Total authentication events | 20 |
| Successful logins | 6 |
| Failed logins | 14 |
| Unique source IPs with failures | 4 |
| Suspicious source IPs | 2 |
| Flagged IPs with successful logins | 1 |

### Suspicious Source IPs

| Source IP | Failed Attempts | Successful Logins |
|---|---:|---:|
| `203.0.113.50` | 6 | 1 |
| `198.51.100.25` | 5 | 0 |

### Security Analysis

- `203.0.113.50` generated repeated failed login attempts targeting the `admin` and `root` accounts, followed by a successful administrator login. This pattern warrants further investigation for possible password guessing or unauthorized access.
- `198.51.100.25` generated failed authentication attempts across five different usernames, suggesting possible password spraying or credential stuffing.

These patterns are indicators of suspicious activity, not proof of a successful attack or account compromise.

## Testing

Manual functional testing covered:

- Default and explicit log file paths.
- Correct authentication event counts.
- IP and username aggregation.
- Detection threshold boundary conditions.
- Successful login correlation.
- Empty log files.
- Missing input files.
- No suspicious activity scenarios.

## Limitations

- Currently supports a simplified SSH authentication log format.
- Uses fixed field positions for extracting usernames and IP addresses.
- Detection counts failures across the entire input file rather than within a defined time window.
- The threshold is configured directly in the Bash script.
- Event correlation does not automatically establish chronological ordering.
- Legitimate authentication failures may generate false positives.
- Distributed attacks may evade per-IP threshold detection.

## Future Improvements

- Python-based implementation.
- Configurable command-line detection thresholds.
- Regular expression-based log parsing.
- Time-window-based detection.
- Chronological event correlation.
- CSV and JSON report generation.
- Automated unit tests.
- Support for additional authentication log formats.

## Skills Demonstrated

- Linux administration and command-line proficiency
- Bash scripting and security automation
- Log parsing and data aggregation
- Authentication security
- Threshold-based detection engineering
- Security event correlation
- SOC alert investigation
- Software testing and version control

## Disclaimer

This project is intended for educational and defensive cybersecurity purposes. All included authentication logs are synthetic. Suspicious activity identified by the analyzer should be investigated and validated before taking security enforcement actions.
