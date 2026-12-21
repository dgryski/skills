package main

import "time"

func sum(n int) int {
	s := 0
	for i := 1; i <= n; i++ {
		s += i
	}
	return s
}

func main() {
	time.Sleep(2 * time.Second)
	println("sum", sum(1000))
	println("product", 6*7)
}
