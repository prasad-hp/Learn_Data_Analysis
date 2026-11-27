

list = [100, 29, 7, 5, 6, 32, 2, 102, 17]
first = 0

for i in list:
    if first < i:
        second = first
        first = i
    elif second < i and i != first:
        second = i
print(first, second)

