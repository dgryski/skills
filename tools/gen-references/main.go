package main

import (
	"flag"
	"fmt"
	"os"
)

func main() {
	tinygoSrc := flag.String("tinygo-src", "", "path to a TinyGo source checkout")
	version := flag.String("version", "", "TinyGo version of the checkout")
	skills := flag.String("skills", "skills", "skills directory")
	flag.Parse()

	if *tinygoSrc == "" || *version == "" {
		flag.Usage()
		os.Exit(2)
	}

	// TODO: write tinygo-boards/references/<target>.md from targets/*.json and src/machine/board_*.go,
	// tinygo/references/stdlib-support.md from the stdlib test results, and set metadata.tinygo-version.
	fmt.Fprintf(os.Stderr, "gen-references: not implemented (src %s, version %s, skills %s)\n", *tinygoSrc, *version, *skills)
	os.Exit(1)
}
