#!/bin/bash

# Zmienna do odpytywania bazy danych
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Pytanie o nazwę użytkownika
echo "Enter your username:"
read USERNAME

# Pobranie danych użytkownika z bazy
USER_ID=$($PSQL "SELECT user_id FROM users WHERE username = '$USERNAME'")

# Jeśli to nowy użytkownik
if [[ -z $USER_ID ]]
then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  # Dodanie użytkownika do bazy
  INSERT_USER_RESULT=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
  # Pobranie jego nowego ID
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username = '$USERNAME'")
else
  # Jeśli użytkownik już istnieje, pobierz statystyki gier
  GAMES_PLAYED=$($PSQL "SELECT COUNT(*) FROM games WHERE user_id = $USER_ID")
  BEST_GAME=$($PSQL "SELECT MIN(guesses) FROM games WHERE user_id = $USER_ID")
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# Wygenerowanie losowej liczby (1 - 1000)
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))
GUESS_COUNT=0

echo "Guess the secret number between 1 and 1000:"

# Pętla zgadywania
while read GUESS
do
  # Sprawdzenie, czy wejście jest liczbą całkowitą
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  else
    # Zwiększenie licznika prób dla poprawnej liczby
    ((GUESS_COUNT++))
    
    # Sprawdzenie warunków wygranej i podpowiedzi
    if [[ $GUESS -eq $SECRET_NUMBER ]]
    then
      break
    elif [[ $GUESS -gt $SECRET_NUMBER ]]
    then
      echo "It's lower than that, guess again:"
    else
      echo "It's higher than that, guess again:"
    fi
  fi
done

# Zapisanie wyniku do tabeli games
INSERT_GAME_RESULT=$($PSQL "INSERT INTO games(user_id, guesses) VALUES($USER_ID, $GUESS_COUNT)")

# Komunikat o wygranej
echo "You guessed it in $GUESS_COUNT tries. The secret number was $SECRET_NUMBER. Nice job!"
