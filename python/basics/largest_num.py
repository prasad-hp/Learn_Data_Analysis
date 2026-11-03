first = float(input('Enter first number :'))
second = float(input('Enter second number :'))
third = float(input('Enter third number :'))

largest = first

if largest > second:
    largest = second

if third > largest:
    largest = third


print('Largest number: ', largest) 