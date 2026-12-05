#!/system/bin/sh

echo "$0 start with $1"

echo "$0 copy logfs"

journey_logfs=/data/journey_log/logfs
qc_logfs=/mnt/logfs

mkdir -p $journey_logfs
rm -rfv $journey_logfs/*
cp -pvf $qc_logfs/UefiLog* $journey_logfs/
chmod 0644 $journey_logfs/*

last_file=`ls -t $journey_logfs/UefiLog* | head -n 1`
echo "$0 last_file "$last_file
system/bin/cp -pvf $last_file $journey_logfs/uefi.log

echo "$0 unmount logfs"
setprop sys.journey.logfs.mount 0
