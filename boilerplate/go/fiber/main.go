package main

import (
	"os"

	"github.com/gofiber/fiber/v2"
)

func main() {
	app := fiber.New()

	app.Get("/", rootHandler)
	app.Get("/health", healthHandler)

	port := os.Getenv("PORT")
	if port == "" {
		port = "8082"
	}

	if err := app.Listen(":" + port); err != nil {
		panic(err)
	}
}
