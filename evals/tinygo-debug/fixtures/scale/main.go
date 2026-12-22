package main

type point struct {
	X, Y int
	Name string
}

//go:noinline
func scale(pts []point, k int) int {
	total := 0
	for i := range pts {
		pts[i].X *= k
		total += pts[i].X + pts[i].Y
	}
	return total
}

func main() {
	pts := []point{{1, 2, "one"}, {3, 4, "two"}}
	println(scale(pts, 10))
}
