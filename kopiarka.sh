#!/bin/bash

# Author           : Kacper Mikołajuk ( s198254@student.pg.edu.pl )
# Created On       : 14.05.2024
# Last Modified By : Kacper Mikołajuk ( s198254@student.pg.edu.pl )
# Last Modified On : 17.05.2024 
# Version          : 1.1
#
# Description      : kopiowanie folderow wg harmonogramu oraz zarządzanie aktywnymi kopiami.
#
# Licensed under GPL (see /usr/share/common-licenses/GPL for more details
# or contact # the Free Software Foundation for a copy)




# Ścieżka do katalogu, w którym będą zapisywane informacje o aktywnych kopiiach zapasowych
backup_info_dir="$HOME/kopie"
mkdir -p "$backup_info_dir"  # Utworzenie katalogu, jeśli nie istnieje

# Funkcja kopiująca foldery źródłowe do miejsca docelowego
backup_folders() {
    destination="$1"
    for folder in "${source_folders[@]}"
    do
        if [ "$folder" != "$destination" ]; then
            cp -r "$folder" "$destination"
            if [ $? -ne 0 ]; then
                echo "Błąd: Nie udało się skopiować folderu $folder"
            fi
        else
            echo "Błąd: Miejsce docelowe nie może być tym samym folderem co folder źródłowy"
        fi
    done
}

# Funkcja tworząca kopie wg podanego harmonogramu
schedule_backup() {
    local backup_frequency="$1"
    while true
    do
        backup_folders "$destination_folder"
        case "$backup_frequency" in
            "codziennie")
                sleep 24h
                ;;
            "co 2 dni")
                sleep 48h
                ;;
            "co tydzien")
                sleep 7d
                ;;
            "co minute")
                sleep 60
                ;;
            *)
                echo "Błąd: Niepoprawna częstotliwość kopii zapasowej"
                ;;
        esac
    done
}



# Funkcja zapisująca informacje o aktywnej kopii zapasowej do pliku
save_backup_info() {
    local backup_info_file="$backup_info_dir/$(date +%Y%m%d%H%M%S).txt"
    echo "Data: $(date '+%Y-%m-%d %H:%M:%S')" >> "$backup_info_file"
    echo "Miejsce docelowe: $destination_folder" >> "$backup_info_file"
    echo "Foldery źródłowe: ${source_folders[*]}" >> "$backup_info_file"
    echo "Częstotliwość: $backup_frequency" >> "$backup_info_file"
    file_count=$(ls -1 "$backup_info_dir" | wc -l)
    process_count=$((file_count))

   echo "PID procesu kopiarka.sh: $(pgrep -f 'kopiarka.sh' | grep -v $$ | sed -n "${process_count}p")" >> "$backup_info_file"

}

# Funkcja zatrzymująca proces na podstawie PID
stop_process() {
    local pid_to_stop="$1"
    if [ -n "$pid_to_stop" ]; then
        kill "$pid_to_stop"
        echo "Zatrzymano proces o PID: $pid_to_stop"
    else
        echo "Niepoprawny PID procesu"
    fi
}



show_active_backups() {
    clear
    local backup_info_files=("$backup_info_dir"/*)
    if [ ! -e "${backup_info_files[0]}" ]; then
        echo "Brak plików z informacjami o kopii zapasowej"
        return
    fi

    echo "Dostępne kopie zapasowe:"
    for ((i=0; i<${#backup_info_files[@]}; i++)); do
        echo "$((i+1)). $(basename "${backup_info_files[$i]}")"
        echo "   $(grep "Data" "${backup_info_files[$i]}" | cut -d ':' -f 2)"
        echo "   $(grep "Foldery źródłowe" "${backup_info_files[$i]}" | cut -d ':' -f 2)"
        echo "   $(grep "Miejsce docelowe" "${backup_info_files[$i]}" | cut -d ':' -f 2)"
        echo "   $(grep "Częstotliwość" "${backup_info_files[$i]}" | cut -d ':' -f 2)"
    done

    read -p "Wybierz kopię zapasową do zatrzymania (lub wpisz 0 aby powrócić do menu): " choice

    if [ "$choice" -eq 0 ]; then
        clear
        return
    fi
    choice=$((choice-1))

    if [ $choice -ge 0 ] && [ $choice -lt ${#backup_info_files[@]} ]; then
        local pid_file="${backup_info_files[$choice]}"
        local backup_pid=$(grep "PID procesu kopiarka.sh" "$pid_file" | cut -d ':' -f 2)
        clear
        stop_process "$backup_pid"
        rm "$pid_file"
        # echo "Usunięto plik $pid_file"
    else
        echo "Niepoprawny wybór"
    fi
}



if [ "$#" -eq 0 ]; then
# Pętla dla interakcji z użytkownikiem
    while true; do
        echo "Co chcesz zrobić?"
        echo "1. Utwórz nową kopię zapasową" 
        echo "2. Pokaż/Usuń aktywne kopie zapasowe"
        echo "3. Wyjdź"
        read -p "Wybierz opcję (1/2/3): " option
        if [ -z "$option" ]; then
        clear
        continue
    fi
        case $option in
            1)
                clear
                echo "Wybierz foldery do skopiowania (oddzielone spacją): "
                read -a source_folders

                if [ ${#source_folders[@]} -eq 0 ]; then
                    clear
                    echo "Błąd: Nie podano folderów do skopiowania"
                    continue
                fi

                for folder in "${source_folders[@]}"; do
                    if [ ! -d "$folder" ]; then
                        clear
                        echo "Błąd: Folder '$folder' nie istnieje"
                        continue 2
                    fi
                done

                echo "Podaj miejsce docelowe dla kopii zapasowej: "
                read destination_folder

                if [ -z "$destination_folder" ]; then
                    clear
                    echo "Błąd: Nie podano folderu docelowego"
                    continue
                fi

                echo "Wybierz częstotliwość kopii zapasowej (codziennie, co 2 dni, co tydzien, co minute): "
                read backup_frequency

                case "$backup_frequency" in
                    "codziennie" | "co 2 dni" | "co tydzien" | "co minute")
                        schedule_backup "$backup_frequency" &
                        save_backup_info
                        ;;
                    *)
                        echo "Błąd: Niepoprawna częstotliwość kopii zapasowej"
                        ;;
                esac
            ;;
            2) show_active_backups;;
            3) exit;;
            *) echo "Niepoprawna opcja";;
        esac
        done
#Obsługa uruchomienia programu wraz z argumentami startowymi
elif [ "$#" -eq 3 ]; then
    source_folders="$1"
    destination_folder="$2"
    backup_frequency="$3"

    if [ ! -d "$source_folders" ]; then
        echo "Błąd: Podany folder źródłowy nie istnieje"
        exit 1
    fi

# Konwersja częstotliwości na odpowiednią postać
    case "$backup_frequency" in
        "1m") converted_frequency="co minute" ;;
        "1d") converted_frequency="codziennie" ;;
        "2d") converted_frequency="co 2 dni" ;;
        "7d") converted_frequency="co tydzien" ;;
    esac

    case "$converted_frequency" in
        "codziennie" | "co 2 dni" | "co tydzien" | "co minute")
            schedule_backup "$converted_frequency" &
            save_backup_info
        ;;
        *)
            echo "Błąd: Niepoprawna częstotliwość kopii zapasowej"
            echo "Akceptowana częstotliwość: 1m, 1d, 2d, 7d"
            exit 1
        ;;
    esac

    echo "Pomyślnie zaplanowano tworzenie kopii zapasowej"
else
    echo "Nieprawidłowa liczba argumentów. Użycie: $0 <ścieżka_źródłowa> <ścieżka_docelowa> <częstotliwość>"
    exit 1
fi


