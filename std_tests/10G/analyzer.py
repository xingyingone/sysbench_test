import os
import re

log_names = ["point select log", "inplace update log","inplace index update log"]
log_file_names = ["point_select_log10G", "inplace_update10G","inplace_index_update10G"]   # file names
RESULT_DIR = "res" # path to store results


def analyze():
    if os.path.exists(RESULT_DIR):
        print(str(RESULT_DIR) + " has exists, backup it first!")
        exit(1)
    else:
        os.mkdir(RESULT_DIR)
    if len(log_names) != len(log_file_names):
        print("list \"log_names\"'s length does not match with list \"log_file_names\"")
        exit(1)
    global num_thd
    for i in range(len(log_names)):
        if os.path.exists(log_file_names[i]):
            sum = []
            names = []
            fwrite = open(os.path.join(RESULT_DIR, str(log_file_names[i]) + ".csv"), "w")
            for root, dirs, files in os.walk(log_file_names[i], topdown=False):
                for name in files:
                    names.append([(int)(re.sub("\D", "",name)), name])
                names.sort(key=(lambda x:x[0]))
                for id, name in names:
                    cur = os.path.join(root, name)
                    stage = -1
                    for line in open(cur, "r"):
                        if stage == -1:
                            pos = line.find("Number of threads:")
                            if pos != -1:
                                stage = 0
                                try:
                                    num_thd = int(line[pos+len("Number of threads:"):].strip('\n'))
                                    fwrite.writelines(str(num_thd) + " thread(s):" + "\n")
                                    fwrite.writelines("timer,qps,rps,wps,ops,%CPU,%UTIL" + "\n")
                                except ValueError:
                                    print("Log File Format error")
                                    fwrite.close()
                                    exit(1)
                        if stage == 0:
                            if line[0] == '[':
                                templ = line.strip('\n').split(' ')
                                # print(templ[7] + "," + templ[8] + "," + templ[10])
                                if len(templ) != 18:
                                    print("Log File Format error")
                                    fwrite.close()
                                    exit(1)
                                try:
                                    c_timer = int(templ[1][:-1])
                                    qps = float(templ[8])
                                    rwo = templ[10].strip('(').strip(')').split('/')
                                    fwrite.writelines(str(c_timer) + "," + str(qps) + "," + ",".join(rwo) + "\n")
                                except ValueError:
                                    print("Log File Format error")
                                    fwrite.close()
                                    exit(1)
                            elif line.find('SQL statistics') != -1:
                                stage = 1
                            else:
                                pass
                        if stage == 1:
                            if line.find("queries:") != -1:
                                try:
                                    qps = float(line.split('(')[-1].split(' ')[0])
                                    sum.append([num_thd, qps])
                                except ValueError:
                                    print("Log File Format error")
                                    fwrite.close()
                                    exit(1)
                                break
                    fwrite.writelines("\n\n\n")
                break
            sum.sort(key=(lambda x:x[0]))
            fwrite.writelines("Summary: \n")
            fwrite.writelines("th_num,qps,%CPU,%IO\n")
            for thd, t_qps in sum:
                fwrite.writelines(str(thd) + "     " + str(t_qps) + "\n")
            fwrite.close()
        else:
            print("[ skip ] Point select log " + str(log_file_names[i]) + " does not exist.")


if __name__ == '__main__':
    analyze()
