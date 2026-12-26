// Command identity runs the identity service.
package main

import (
	"os"

	"github.com/pratyoos/our-sawari-api/pkg/config"
	"github.com/pratyoos/our-sawari-api/pkg/logging"
	"github.com/pratyoos/our-sawari-api/pkg/server"
)

func main() {
	log := logging.New("identity")

	if err := server.Run(log, ":"+config.String("PORT", "8080"), server.NewMux()); err != nil {
		log.Error("server stopped", "error", err)
		os.Exit(1)
	}
}
