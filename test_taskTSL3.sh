 #!/bin/bash
#Проверялось на Ubuntu 24.04.2 LTS

#Переменные
SERVER_NAME=${1:-unknown_SERVER_NAME}
SERVER_DATE=$(date +%d_%m_%Y)

ERROR_NAME="${SERVER_NAME}_${SERVER_DATE}_failed.out"
RUNNING_NAME="${SERVER_NAME}_${SERVER_DATE}_running.out"
REPORT_NAME="${SERVER_NAME}_${SERVER_DATE}_report.out"
ARCHIVE_NAME="archives/${SERVER_NAME}_${SERVER_DATE}.tar.gz"

# Получаем данные с сервера
LIST=$(curl -s https://raw.githubusercontent.com/GreatMedivack/files/master/list.out)

# Обрабатываем полученные данные
awk '$3=="Error" || $3=="CrashLoopBackOff" {
  sub(/-[^-]+-[^-]+$/, "", $1); 
  print $1
}' <<< "$LIST" > "$ERROR_NAME"

awk '$3=="Running" {
  sub(/-[^-]+-[^-]+$/, "", $1);
  print $1
}' <<< "$LIST" > "$RUNNING_NAME"

# Создаём отчёт
> "$REPORT_NAME"
chmod a+r "$REPORT_NAME"

NUM_OF_RUNNING="Количество работающих сервисов: $(wc -l < "$RUNNING_NAME")"
NUM_OF_ERRORS="Количество сервисов с ошибками: $(wc -l < "$ERROR_NAME")"

echo $NUM_OF_RUNNING > "$REPORT_NAME"
echo $NUM_OF_ERRORS >> "$REPORT_NAME"
echo "Пользователь: "$(whoami) >> "$REPORT_NAME"
echo "Дата: "$SERVER_DATE >> "$REPORT_NAME"

# Создаём папку с архивами, если её нет
mkdir -p archives

# Создаём архив, если нет архива с тем же именем
if [ ! -f "$ARCHIVE_NAME" ]; then
  tar -czf "$ARCHIVE_NAME" "$ERROR_NAME" "$RUNNING_NAME" "$REPORT_NAME"
  # Удаляем файлы
  rm -f "$ERROR_NAME" "$RUNNING_NAME" "$REPORT_NAME"
else 
  echo "Такой архив уже существует!"
  # Удаляем файлы
  rm -f "$ERROR_NAME" "$RUNNING_NAME" "$REPORT_NAME"
  exit
fi

# Проверяем целостность архива
if tar -tzf "$ARCHIVE_NAME" > /dev/null 2>&1; then
  echo "Архив успешно создан!"
else
  echo "Архив поврежден!"
fi