#!/bin/bash
touch contacts.txt

while true
do
  echo "1. Add"
  echo "2. Search"
  echo "3. Show All"
  echo "4. Quit"
  read -p "Choose: " c

  case $c in
    1)
      read -p "Name: " name
      read -p "Number: " num
      echo "$name | $num" >> contacts.txt
      ;;
    2)
      read -p "Search name: " s
      grep -i "$s" contacts.txt
      ;;
    3)
      cat contacts.txt
      ;;
    4)
      exit
      ;;
  esac
done
