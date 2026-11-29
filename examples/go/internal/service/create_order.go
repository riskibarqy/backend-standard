// Package service implements ordering use cases and the ports they need.
package service

import (
	"context"
	"fmt"

	"example.com/backend-standard/reference/internal/domain"
)

// OrderWriter writes the order and its outbound event in a shared transaction.
type OrderWriter interface {
	InsertOrder(ctx context.Context, order domain.Order) error
	InsertOrderCreated(ctx context.Context, order domain.Order) error
}

// OrderTransactions commits the work only when the callback succeeds.
type OrderTransactions interface {
	WithinTransaction(ctx context.Context, work func(context.Context, OrderWriter) error) error
}

// CreateOrderInput carries the verified tenant and the requested item.
type CreateOrderInput struct {
	TenantID string
	SKU      string
	Quantity int
}

// CreateOrder runs the order creation use case.
type CreateOrder struct {
	transactions OrderTransactions
	newID        func() string
}

// NewCreateOrder supplies the transaction and ID generation ports.
func NewCreateOrder(transactions OrderTransactions, newID func() string) CreateOrder {
	return CreateOrder{transactions: transactions, newID: newID}
}

// Run creates an order and records its publication intent atomically.
func (uc CreateOrder) Run(ctx context.Context, input CreateOrderInput) (domain.Order, error) {
	order, err := domain.NewOrder(uc.newID(), input.TenantID, input.SKU, input.Quantity)
	if err != nil {
		return domain.Order{}, err
	}

	err = uc.transactions.WithinTransaction(ctx, func(txCtx context.Context, writer OrderWriter) error {
		if err := writer.InsertOrder(txCtx, order); err != nil {
			return fmt.Errorf("insert order: %w", err)
		}
		if err := writer.InsertOrderCreated(txCtx, order); err != nil {
			return fmt.Errorf("insert order-created event: %w", err)
		}
		return nil
	})
	if err != nil {
		return domain.Order{}, fmt.Errorf("create order transaction: %w", err)
	}

	return order, nil
}
