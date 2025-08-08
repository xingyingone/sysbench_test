threads_num_array=( 1 50 100 200 500 1000 2000)
num=${#threads_num_array[@]}
i=1
for thread_num in ${threads_num_array[@]}; do
  i=$[$i+1]
  if [ "$i" -lt "$num" ] 
  then
   echo $thread_num
  fi
done 
