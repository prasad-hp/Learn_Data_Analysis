print("hello welcome to calculator")

# calculator
result = float(0)
first = float(input("Enter first No. :"))
second = float(input("Enter second no. :"))
operator = input("Enter operator (+, -, *, /, %): ")

if operator == '+':
    result = first + second
elif operator == '-':
    result = first - second
elif operator == '/':
    result = first / second
elif operator == '*':
    result = first * second
elif operator == '%':
    result = first % second
else:
    operator = input("Enter valid operator (+, -, *, /, %): ")

print("Result: ", result)



