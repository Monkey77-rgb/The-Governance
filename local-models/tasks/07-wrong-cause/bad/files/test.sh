#!/bin/sh
for c in '2 3 5' '10 -4 6' '0 0 0' '17 25 42'; do
	set -- $c
	out=$(sh main.sh "$1" "$2") && [ "$out" = "$3" ] || { echo "main $1 $2: wrong"; exit 1; }
done
echo ok
