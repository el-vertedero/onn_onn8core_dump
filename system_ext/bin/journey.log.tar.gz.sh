#!/system/bin/sh

echo "$0 start with $1";
target=$1

#remove the ./
if test "${target:0:2}" = "./"
then
target=${target:2}
echo trim target $target
fi

if [ -d "$target" ]; then
cmd1="tar czvf $1.tar.gz $target/*"
else
cmd1="tar czvf $1.tar.gz $target"
fi

cmd2="rm -rvf $target"

echo $cmd1
$cmd1

echo $cmd2
$cmd2

exit
