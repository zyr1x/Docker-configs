#!/bin/bash

# Установка JAVA_HOME в зависимости от версии Java
case "$JAVA_VERSION" in
    17) export JAVA_HOME=$JAVA17_HOME ;;
    23) export JAVA_HOME=$JAVA23_HOME ;;
    *) export JAVA_HOME=$JAVA23_HOME ;;
esac

echo "JAVA_HOME set to $JAVA_HOME"

# Установка рабочей директории для сервера
cd /opt/minecraft/server || { echo "Failed to change directory to /opt/minecraft/server"; exit 1; }

# Проверка наличия jar файла сервера
if [ ! -f /opt/minecraft/server/${JAR_FILE} ]; then
    echo "Error: /opt/minecraft/server/${JAR_FILE} not found!"
    exit 1
fi

# Проверка прав доступа к jar файлу
if [ ! -r /opt/minecraft/server/${JAR_FILE} ]; then
    echo "Error: /opt/minecraft/server/${JAR_FILE} is not readable!"
    exit 1
fi

# Создаем директорию для логов, если она не существует
mkdir -p /opt/minecraft/logs || { echo "Failed to create directory /opt/minecraft/logs"; exit 1; }

# Создаем или подключаемся к постоянной tmux сессии
tmux new-session -d -s ${SERVER_NAME} || tmux attach-session -t ${SERVER_NAME}

# Запуск сервера в цикле внутри tmux
tmux send-keys -t ${SERVER_NAME} '
while true; do
    java${JAVA_VERSION} ${FLAGS} -jar ${JAR_FILE}
    echo "[ВНИМАНИЕ] Сервер отключился. Автоматический запуск через 5 секунд."
    sleep 5
done
' Enter

# Ожидание завершения контейнера
tail -f /dev/null
