// Package domain defines the ordering application's business data.
package domain

import (
	"errors"
	"regexp"
)

// ErrInvalidOrder indicates that an order violates an input invariant.
var ErrInvalidOrder = errors.New("invalid order")

var skuPattern = regexp.MustCompile(`^[A-Z0-9_-]{1,64}$`)

// Order represents an accepted order belonging to one tenant.
type Order struct {
	ID       string
	TenantID string
	SKU      string
	Quantity int
}

// NewOrder validates the input and constructs an order.
func NewOrder(id, tenantID, sku string, quantity int) (Order, error) {
	if id == "" || tenantID == "" || !skuPattern.MatchString(sku) || quantity < 1 || quantity > 100 {
		return Order{}, ErrInvalidOrder
	}

	return Order{ID: id, TenantID: tenantID, SKU: sku, Quantity: quantity}, nil
}
