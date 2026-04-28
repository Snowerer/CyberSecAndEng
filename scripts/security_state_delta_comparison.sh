#!/bin/bash

# Upewniamy się, że skrypt generujący snapshot istnieje
if [ ! -f "runtime_snapshot.sh" ]; then
    echo "Błąd: Brak skryptu runtime_snapshot.sh w bieżącym katalogu."
    exit 1
fi

echo "Pobieranie pierwszego snapshota..."
# Tworzymy pierwszy snapshot i chwytamy nazwę zapisanego pliku z jego wyjścia
SNAPSHOT1_OUTPUT=$(./runtime_snapshot.sh)
FILE1=$(echo "$SNAPSHOT1_OUTPUT" | grep "Snapshot saved to" | awk '{print $4}')

# Zatrzymujemy na chwilę skrypt, żeby zasymulować "short delay"
echo "Czekam 5 sekund..."
sleep 5

echo "Pobieranie drugiego snapshota..."
# Tworzymy drugi snapshot i łapiemy nazwę
SNAPSHOT2_OUTPUT=$(./runtime_snapshot.sh)
FILE2=$(echo "$SNAPSHOT2_OUTPUT" | grep "Snapshot saved to" | awk '{print $4}')

echo "Porównywanie stanów..."
echo "Plik 1: $FILE1"
echo "Plik 2: $FILE2"
echo ""

# Funkcja pomocnicza do ekstrakcji danych z pliku snapshota
extract_value() {
    local file=$1
    local key=$2
    # Wyciągamy wartość i pozbywamy się ewentualnych białych znaków na początku/końcu
    grep "^$key:" "$file" | cut -d':' -f2- | awk '{$1=$1};1'
}

# Wyciąganie wartości ze snapshota 1
TOP_CPU1=$(extract_value "$FILE1" "Top CPU process")
UNAUTH_COUNT1=$(extract_value "$FILE1" "Unauthorized processes")
STATUS1=$(extract_value "$FILE1" "Incident classification")

# Wyciąganie wartości ze snapshota 2
TOP_CPU2=$(extract_value "$FILE2" "Top CPU process")
UNAUTH_COUNT2=$(extract_value "$FILE2" "Unauthorized processes")
STATUS2=$(extract_value "$FILE2" "Incident classification")

# Porównywanie procesów CPU (sprawdzamy różnice w całym ciągu znaków, bo może się zmienić PID lub proc)
if [ "$TOP_CPU1" = "$TOP_CPU2" ]; then
    CPU_CHANGED="NO"
else
    CPU_CHANGED="YES"
fi

# Porównywanie ilości nieautoryzowanych procesów
if [ "$UNAUTH_COUNT1" -eq "$UNAUTH_COUNT2" ]; then
    UNAUTH_CHANGED="NO"
else
    UNAUTH_CHANGED="YES ($UNAUTH_COUNT1 -> $UNAUTH_COUNT2)"
fi

# Porównywanie statusu
if [ "$STATUS1" = "$STATUS2" ]; then
    STATUS_CHANGED="NO"
else
    STATUS_CHANGED="YES ($STATUS1 -> $STATUS2)"
fi

# Generowanie raportu końcowego
echo "STATE CHANGE DETECTED:"
echo "Top CPU process changed: $CPU_CHANGED"
echo "Unauthorized process count changed: $UNAUTH_CHANGED"
echo "Incident classification changed: $STATUS_CHANGED"
