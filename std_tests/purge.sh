sql1="show binary logs;"
port_num=(20000 20001 20002 20003)
ip_num=("9.42.3.8"  "9.41.134.187" "9.42.3.198")
mkdir -p  ./test_log
num1=${#port_num[@]}
num2=${#ip_num[@]}

echo "$num1"
echo "$num2"

for((i=0;i<=$num1;i++));
do
      for((j=0;j<=$num2;j++));
      do
	port=${port_num[$i]}
        ip=${ip_num[$j]}
	echo > ./test_log/test_${i}_${j}.txt
	mysql -umysql -pmysql -P$port -h$ip -e "${sql1}" > ./test_log/test_${i}_${j}.txt  &
        sleep 10
	RES_LINE=`wc -l  ./test_log/test_${i}_${j}.txt | awk '{print $1}'`;echo $RES_LINE
	if [ $RES_LINE > 10 ] ; then
        	num=`tail -n 1  ./test_log/test_${i}_${j}.txt|awk '{print $1}'`
		echo $num
		log_num=\'$num\'
		echo $log_num
		sql=" set global max_connections=10000;purge binary logs to $log_num;"
		echo $sql
                echo "purge ${port_num[$i]}"
		mysql -umysql -pmysql -P$port -h$ip -e "${sql}" &
	fi
      done
done
wait
echo "done"

