// Command check tests this edition and grades results of the test tasks.
//
//	check edition <local-models folder> <repository folder>
//	check grade <task folder> <result folder>
//
// It only reads files; it starts nothing and has no network code.
package main

import (
	"fmt"
	"os"
)

func main() {
	os.Exit(run(os.Args[1:]))
}

func run(args []string) int {
	if len(args) != 3 || (args[0] != "edition" && args[0] != "grade") {
		fmt.Fprintln(os.Stderr, "usage: check edition <local-models> <repository> | check grade <task> <result>")
		return 2
	}
	var faults []string
	if args[0] == "edition" {
		faults = Edition(args[1], args[2])
	} else {
		faults = Grade(args[1], args[2])
		if t, err := load(args[1]); err == nil && t.Read != "" {
			fmt.Println("READ THE ANSWER:", t.Read)
		}
	}
	for _, f := range faults {
		fmt.Println("FAULT:", f)
	}
	if len(faults) > 0 {
		return 1
	}
	fmt.Println("ok")
	return 0
}
