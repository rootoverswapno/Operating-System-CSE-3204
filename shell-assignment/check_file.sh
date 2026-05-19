#!/bin/bash
if [ $# -eq 0 ]
then
  echo "Error: No filename"
  exit
fi

f=$1

if [ -f "$f" ]
then
  if [ -w "$f" ]
  then
    echo "File exists and is writable"
  else
    echo "File exists but is read-only"
  fi
elif [ -d "$f" ]
then
  echo "This is a directory"
else
  echo "Path does not exist"
fi

