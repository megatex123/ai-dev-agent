package feature

import (
	"testing"

	"github.com/stretchr/testify/suite"

	"goravel/tests"
)

type HealthTestSuite struct {
	suite.Suite
	tests.TestCase
}

func TestHealthTestSuite(t *testing.T) {
	suite.Run(t, new(HealthTestSuite))
}

// TestHealthReturnsHealthyStatus makes a real in-process HTTP GET against the
// app's own registered routes (via facades.Testing()'s Http() test client,
// which dispatches through the framework's route.Test(), the same
// httptest.NewRequest-based mechanism Goravel's own framework test suite
// uses) and asserts on the actual JSON response body.
func (s *HealthTestSuite) TestHealthReturnsHealthyStatus() {
	response, err := s.Http(s.T()).Get("/health")
	s.NoError(err)

	response.
		AssertOk().
		AssertExactJson(map[string]any{"status": "healthy"})
}
