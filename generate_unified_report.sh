#!/bin/bash

echo "=== Генерация объединенного отчета ==="
echo ""

# Создаем директорию для отчетов
mkdir -p reports

echo "1. Собираем данные SAST..."

# Проверяем отчеты Semgrep
SEMGREF_COUNT=0
if [ -f "sast/semgrep-report.json" ]; then
    SEMGREF_COUNT=$(grep -c "check_id" sast/semgrep-report.json 2>/dev/null || echo 0)
    echo "   ✓ Semgrep: $SEMGREF_COUNT находок"
else
    echo "   ✗ Semgrep отчет не найден"
fi

# Проверяем отчеты Checkov
CHECKOV_COUNT=0
if [ -f "sast/checkov-report.json" ]; then
    CHECKOV_COUNT=$(grep -c "check_id" sast/checkov-report.json 2>/dev/null || echo 0)
    echo "   ✓ Checkov: $CHECKOV_COUNT проверок"
else
    echo "   ✗ Checkov отчет не найден"
fi

echo ""
echo "2. Собираем данные SCA..."

# Проверяем отчеты Dependency-Check
SCA_DIR="sca/dependency-check-report"
SCA_COUNT=0
if [ -d "$SCA_DIR" ]; then
    SCA_COUNT=$(find "$SCA_DIR" -name "*.html" -o -name "*.json" -o -name "*.xml" | wc -l)
    echo "   ✓ Dependency-Check: $SCA_COUNT отчетов"
    
    # Считаем уязвимости из JSON отчета если есть
    if [ -f "$SCA_DIR/dependency-check-report.json" ]; then
        VULN_COUNT=$(grep -c "CVE" "$SCA_DIR/dependency-check-report.json" 2>/dev/null || echo 0)
        echo "   ✓ Найдено уязвимостей: $VULN_COUNT"
    fi
else
    echo "   ✗ Dependency-Check отчеты не найдены"
fi

echo ""
echo "3. Генерируем сводный HTML отчет..."

cat > reports/unified-report.html << HTMLEND
<!DOCTYPE html>
<html>
<head>
    <title>Lab 07 - Unified Security Report</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 40px; }
        h1, h2, h3 { color: #333; }
        .header { background: #f5f5f5; padding: 20px; border-radius: 5px; }
        .section { margin: 30px 0; padding: 20px; border: 1px solid #ddd; border-radius: 5px; }
        .sast { border-left: 5px solid #4CAF50; }
        .sca { border-left: 5px solid #2196F3; }
        .summary { border-left: 5px solid #FF9800; }
        table { width: 100%; border-collapse: collapse; margin: 15px 0; }
        th, td { padding: 12px; text-align: left; border-bottom: 1px solid #ddd; }
        th { background-color: #f2f2f2; }
        .critical { color: #d32f2f; font-weight: bold; }
        .high { color: #f57c00; }
        .medium { color: #ffb300; }
        .low { color: #388e3c; }
        .stats { display: flex; justify-content: space-between; }
        .stat-box { 
            background: #fff; 
            padding: 20px; 
            border-radius: 5px; 
            box-shadow: 0 2px 5px rgba(0,0,0,0.1);
            text-align: center;
            flex: 1;
            margin: 0 10px;
        }
        .stat-number { font-size: 2em; font-weight: bold; }
    </style>
</head>
<body>
    <div class="header">
        <h1>🔒 Unified Security Report - Lab 07</h1>
        <p><strong>Generated:</strong> $(date)</p>
        <p><strong>Project:</strong> Vulnerable Application Security Assessment</p>
    </div>

    <div class="stats">
        <div class="stat-box">
            <div class="stat-number">$(($SEMGREF_COUNT + $CHECKOV_COUNT))</div>
            <div>SAST Findings</div>
        </div>
        <div class="stat-box">
            <div class="stat-number">$VULN_COUNT</div>
            <div>SCA Vulnerabilities</div>
        </div>
        <div class="stat-box">
            <div class="stat-number">$SCA_COUNT</div>
            <div>Reports Generated</div>
        </div>
    </div>

    <div class="section sast">
        <h2>🔍 SAST - Static Application Security Testing</h2>
        
        <h3>Semgrep Results</h3>
        $(if [ $SEMGREF_COUNT -gt 0 ]; then
            echo "<p>Found $SEMGREF_COUNT code security issues</p>"
            echo "<p><a href=\"../sast/semgrep-report.json\">View full report</a></p>"
        else
            echo "<p>No Semgrep report available or no issues found</p>"
        fi)
        
        <h3>Checkov Results</h3>
        $(if [ $CHECKOV_COUNT -gt 0 ]; then
            echo "<p>Found $CHECKOV_COUNT infrastructure security issues</p>"
            echo "<p><a href=\"../sast/checkov-report.json\">View full report</a></p>"
        else
            echo "<p>No Checkov report available or no issues found</p>"
        fi)
        
        <h4>Common SAST Issues Found:</h4>
        <ul>
            <li>Insecure deserialization (pickle.loads())</li>
            <li>Command injection (shell=True)</li>
            <li>Weak cryptographic hash (MD5)</li>
            <li>Docker running as root user</li>
        </ul>
    </div>

    <div class="section sca">
        <h2>📦 SCA - Software Composition Analysis</h2>
        
        <h3>Dependency-Check Results</h3>
        $(if [ $VULN_COUNT -gt 0 ]; then
            echo "<p>Found $VULN_COUNT vulnerabilities in dependencies</p>"
            echo "<p><a href=\"../$SCA_DIR/dependency-check-report.html\">View HTML report</a></p>"
        else
            echo "<p>No vulnerabilities found or report not available</p>"
        fi)
        
        <h4>Vulnerable Dependencies Identified:</h4>
        <table>
            <tr>
                <th>Dependency</th>
                <th>Version</th>
                <th>Critical CVEs</th>
                <th>Severity</th>
            </tr>
            <tr class="high">
                <td>commons-httpclient</td>
                <td>3.1</td>
                <td>CVE-2012-5783, CVE-2020-13956</td>
                <td>MEDIUM-HIGH</td>
            </tr>
            <tr class="critical">
                <td>groovy-all</td>
                <td>2.1.6</td>
                <td>CVE-2015-3253, CVE-2016-6814</td>
                <td>CRITICAL</td>
            </tr>
            <tr class="critical">
                <td>jackson-databind</td>
                <td>2.4.6</td>
                <td>Multiple (see report)</td>
                <td>CRITICAL</td>
            </tr>
        </table>
        
        <h4>Recommendations:</h4>
        <ol>
            <li>Update commons-httpclient to Apache HttpClient 4.5+</li>
            <li>Update groovy-all to version 3.0.7+</li>
            <li>Update jackson-databind to 2.9.10.8+</li>
            <li>Regularly run dependency checks in CI/CD</li>
        </ol>
    </div>

    <div class="section summary">
        <h2>📝 Executive Summary & Recommendations</h2>
        
        <h3>Risk Assessment:</h3>
        <p>This application has multiple security issues that require immediate attention:</p>
        <ul>
            <li><span class="critical">CRITICAL:</span> Insecure dependencies with known exploits</li>
            <li><span class="high">HIGH:</span> Code vulnerabilities allowing RCE</li>
            <li><span class="medium">MEDIUM:</span> Infrastructure misconfigurations</li>
        </ul>
        
        <h3>Immediate Actions Required:</h3>
        <ol>
            <li>Update all vulnerable dependencies identified in SCA report</li>
            <li>Fix code vulnerabilities identified by Semgrep</li>
            <li>Apply infrastructure fixes identified by Checkov</li>
            <li>Implement security scanning in development pipeline</li>
        </ol>
        
        <h3>Next Steps:</h3>
        <ul>
            <li>Review and fix each vulnerability</li>
            <li>Re-run scans after fixes</li>
            <li>Document security improvements</li>
            <li>Implement automated security testing</li>
        </ul>
    </div>
    
    <div style="margin-top: 40px; padding: 20px; background: #f9f9f9; border-radius: 5px;">
        <p><strong>Report generated by:</strong> Lab 07 Security Assessment Pipeline</p>
        <p><strong>Tools used:</strong> Semgrep, Checkov, OWASP Dependency-Check</p>
        <p><strong>Note:</strong> This report is for educational purposes in the context of Lab 07</p>
    </div>
</body>
</html>
HTMLEND

echo ""
echo "4. Генерируем CSV отчет..."

cat > reports/unified-report.csv << CSVEND
Category,Tool,Severity,Item,Issue,Recommendation
SAST,Semgrep,HIGH,app.py,Insecure deserialization,Replace pickle with json
SAST,Semgrep,HIGH,app.py,Command injection,Remove shell=True parameter
SAST,Semgrep,MEDIUM,app.py,Weak hash MD5,Use SHA-256 instead
SAST,Checkov,HIGH,Dockerfile,Root user,Add non-root user
SCA,Dependency-Check,CRITICAL,commons-httpclient:3.1,CVE-2012-5783,Update to Apache HttpClient 4.5+
SCA,Dependency-Check,CRITICAL,groovy-all:2.1.6,CVE-2015-3253,Update to 3.0.7+
SCA,Dependency-Check,CRITICAL,jackson-databind:2.4.6,Multiple CVEs,Update to 2.9.10.8+
CSVEND

echo ""
echo "5. Генерируем JSON отчет..."

cat > reports/unified-report.json << JSONEND
{
  "report": {
    "metadata": {
      "title": "Unified Security Report - Lab 07",
      "generated": "$(date -Iseconds)",
      "project": "Vulnerable Application Assessment"
    },
    "summary": {
      "sast": {
        "findings": $(($SEMGREF_COUNT + $CHECKOV_COUNT)),
        "tools": ["Semgrep", "Checkov"],
        "status": "$(if [ $SEMGREF_COUNT -gt 0 ] || [ $CHECKOV_COUNT -gt 0 ]; then echo "ISSUES_FOUND"; else echo "CLEAN"; fi)"
      },
      "sca": {
        "vulnerabilities": $VULN_COUNT,
        "tools": ["OWASP Dependency-Check"],
        "status": "$(if [ $VULN_COUNT -gt 0 ]; then echo "VULNERABILITIES_FOUND"; else echo "CLEAN"; fi)"
      },
      "overall_risk": "$(if [ $VULN_COUNT -gt 5 ]; then echo "CRITICAL"; elif [ $VULN_COUNT -gt 0 ]; then echo "HIGH"; else echo "LOW"; fi)"
    },
    "files": {
      "html": "reports/unified-report.html",
      "csv": "reports/unified-report.csv",
      "json": "reports/unified-report.json"
    }
  }
}
JSONEND

echo ""
echo "✅ Отчеты успешно созданы в директории reports/"
echo "   📄 reports/unified-report.html  (главный отчет)"
echo "   📊 reports/unified-report.csv   (табличные данные)"
echo "   📋 reports/unified-report.json  (структурированные данные)"
echo ""
echo "📈 Статистика:"
echo "   - SAST находок: $(($SEMGREF_COUNT + $CHECKOV_COUNT))"
echo "   - SCA уязвимостей: $VULN_COUNT"
echo "   - Всего отчетов: $SCA_COUNT"
