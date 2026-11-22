package main

import (
	"log"
	"os"

	"github.com/gin-gonic/gin"
)

func main() {
	router := gin.Default()
	router.GET("/", rootHandler)
	router.GET("/health", healthHandler)

	port := os.Getenv("PORT")
	if port == "" {
		port = "8081"
	}

	log.Fatal(router.Run(":" + port))
}
