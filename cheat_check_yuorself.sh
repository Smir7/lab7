#!/bin/bash

echo "=== Проверка знаний по лабораторной работе 7 ==="
echo ""

echo "1. Что такое SAST и чем он отличается от SCA?"
echo "   SAST (Static Application Security Testing) - статический анализ исходного кода."
echo "   SCA (Software Composition Analysis) - анализ сторонних зависимостей."
echo ""

echo "2. Какие инструменты SAST мы использовали?"
echo "   - Semgrep: для анализа исходного кода Python"
echo "   - Checkov: для анализа Dockerfile и конфигураций"
echo ""

echo "3. Какие уязвимости нашел Semgrep в app.py?"
echo "   - pickle.loads(): небезопасная десериализация"
echo "   - subprocess.run с shell=True: инъекция команд"
echo "   - hashlib.md5(): слабый хэш"
echo ""

echo "4. Какие проблемы нашел Checkov в Dockerfile?"
echo "   - Отсутствие non-root пользователя (CKV_DOCKER_3)"
echo "   - Возможно другие: HEALTHCHECK, секреты и т.д."
echo ""

echo "5. Какие уязвимости нашел Dependency-Check?"
echo "   - commons-httpclient: CVE-2012-5783, CVE-2020-13956"
echo "   - groovy-all: CVE-2015-3253, CVE-2016-6814, CVE-2020-17521"
echo "   - jackson-databind: множество CVE"
echo ""

echo "6. Как исправить найденные уязвимости?"
echo "   - В Dockerfile: добавить non-root пользователя"
echo "   - В app.py: заменить pickle на json, убрать shell=True, использовать sha256"
echo "   - В зависимостях: обновить версии библиотек"
echo ""

echo "7. Что такое статус 'unknown' в Checkov?"
echo "   Это проверки, где Checkov не может определить контекст"
echo "   Например, HEALTHCHECK - можно пропустить в dev-окружении"
echo ""

echo "✅ Проверка завершена!"
