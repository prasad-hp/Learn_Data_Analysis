
n = int(input('Enter a number :'))

odd = 0
even = 0

for i in range(1, n+1, 2):
    odd = odd + i

for i in range(0, n+1, 2):
    even = even + i

print(f"Sum of odd numbers is {odd} and sum of even numbers is {even}")