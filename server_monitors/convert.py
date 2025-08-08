test_nums = 3
test_counters = [300/20, 1200/20, 1200/20]

if __name__ == '__main__':
    fw = open('overhead.csv', "w")
    cnt = 0
    index = 0
    first = False
    for line in open("overhead.log", "r"):
        if cnt == test_counters[index]:
            index += 1
            fw.writelines()
        fw.writelines((','.join(line.split())) + "\n")
