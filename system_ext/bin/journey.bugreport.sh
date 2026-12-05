#!/system/bin/sh

echo "$0";

if [ ! -d /sdcard  ];then
    echo sdcard not exist
    exit -1
else
    echo sdcard exist
fi

echo "wait bugreport " `getprop init.svc.journey_bugreport_native`
while true
do
    JOURNEY_BUGREPORT_NATIVE=`getprop init.svc.journey_bugreport_native`
    if [ $JOURNEY_BUGREPORT_NATIVE == "stopped" ];then
        break
    else
        sleep 5
    fi
done
echo "wait bugreport completed"
echo "move to sdcard:"
mkdir -pv /sdcard/Logs/BugReport/
/system/bin/mv -vf /bugreports/* /sdcard/Logs/BugReport/
