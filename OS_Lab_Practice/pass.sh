#!/bin/bash
echo "Enter your marks"
read mark
if [ $mark -ge 40 ]; then
   echo "Pass"
else
   echo "Not Pass"
fi
