
sql="set global thread_handling=pool-of-threads;set global thread_pool_oversubscribe=10;"
if [ $# -eq 1 ] && [ $1 -eq 0 ] ; then
       sql="set global thread_handling=one-thread-per-connection;"
fi


port_num=(20000 20001 20002 20003)
ip_num=("9.42.3.8"  "9.41.134.187" "9.42.3.198")


for((i=0;i<=3;i++));
do
      for((j=0;j<=2;j++));
      do
	port=${port_num[$i]}
        ip=${ip_num[$j]}
         echo "$sql"
	 mysql -umysql -pmysql -P$port -h$ip -e "${sql}"
      done
done

