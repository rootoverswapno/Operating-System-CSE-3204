#!/bin/bash
echo "enter username:"
read username
echo "Enter password"
read password
echo

match=0
while read stored_user stored_pass
do
if [ "$username" = "$stored_user" ] && [ "$password" = "$stored_pass" ]; then
echo "Wellcome ,$username"
match=1
break
fi
done < userdata.txt
if [ $match -eq 0 ]
echo "Error :Invalid"
fi

