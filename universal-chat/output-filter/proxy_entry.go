package main

import "os"

// Phase 1's main.go remains byte-identical. The strict mode guard keeps this
// entry point dormant for cli, go test, and all unknown invocations.
func init() {
	if len(os.Args) >= 2 && os.Args[1] == "proxy" {
		os.Exit(proxyMain(os.Args[2:]))
	}
}
