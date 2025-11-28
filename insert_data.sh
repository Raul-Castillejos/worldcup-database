#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.
#--------Proceso para poblar tabla teams
echo "Extrayendo equipos únicos del CSV..."

# Crear archivo temporal con equipos únicos
cat games.csv | awk -F',' 'NR>1 {print $3; print $4}' | sort | uniq > temp_teams.txt

# Insertar equipos en la base de datos
while IFS= read -r team_name; do
    if [[ -n "$team_name" ]]; then
      INSERT_RESULT=$($PSQL "INSERT INTO teams(name) VALUES('$team_name')")
        echo "Insertado: $team_name"
    fi
done < temp_teams.txt

# Limpiar archivo temporal
rm temp_teams.txt


#--------Proceso para poblar tabla games
echo "Poblando tabla games..."

cat games.csv | awk -F',' 'NR>1' | while IFS=',' read -r year round winner opponent winner_goals opponent_goals
do  
  # Obtener IDs
  winner_id=$($PSQL "SELECT team_id FROM teams WHERE name='$winner'")
  opponent_id=$($PSQL "SELECT team_id FROM teams WHERE name='$opponent'")
    
  # Validar y insertar
  if [[ -n "$winner_id" && -n "$opponent_id" ]]; then
    $PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($year, '$round', $winner_id, $opponent_id, $winner_goals, $opponent_goals)"
  else
    echo "✗ Error: No se encontraron IDs - Winner:$winner(ID:$winner_id) Opponent:$opponent(ID:$opponent_id)"
  fi
done

echo "Proceso de games completado."