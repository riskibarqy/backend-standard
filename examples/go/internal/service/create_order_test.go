package service

import (
	"context"
	"errors"
	"testing"

	"example.com/backend-standard/reference/internal/domain"
)

func TestCreateOrder(t *testing.T) {
	const orderID = "83f6cbea-6633-4353-87f4-2b8ba3584086"
	const tenantID = "b5411631-a353-4dea-a26a-fb2a333c6c4f"
	orderWriteErr := errors.New("order write failed")
	eventWriteErr := errors.New("event write failed")
	accepted := domain.Order{ID: orderID, TenantID: tenantID, SKU: "WIDGET-1", Quantity: 2}

	tests := []struct {
		name     string
		quantity int
		orderErr error
		eventErr error
		wantErr  error
		want     domain.Order
	}{
		{name: "commits order and its event together", quantity: 2, want: accepted},
		{name: "rejects invalid quantity", quantity: 0, wantErr: domain.ErrInvalidOrder},
		{name: "handles order write failure", quantity: 2, orderErr: orderWriteErr, wantErr: orderWriteErr},
		{name: "handles outbox write failure", quantity: 2, eventErr: eventWriteErr, wantErr: eventWriteErr},
	}

	for _, test := range tests {
		t.Run(test.name, func(t *testing.T) {
			transactions := orderTransactionsFake{orderErr: test.orderErr, eventErr: test.eventErr}
			create := NewCreateOrder(&transactions, func() string { return orderID })
			input := CreateOrderInput{TenantID: tenantID, SKU: "WIDGET-1", Quantity: test.quantity}

			order, err := create.Run(t.Context(), input)
			if !errors.Is(err, test.wantErr) {
				t.Fatalf("Run() error = %v, want %v", err, test.wantErr)
			}
			if order != test.want {
				t.Fatalf("Run() order = %+v, want %+v", order, test.want)
			}
			if transactions.order != test.want || transactions.event != test.want {
				t.Fatalf("committed order = %+v, event = %+v, want both %+v",
					transactions.order, transactions.event, test.want)
			}
		})
	}
}

type orderTransactionsFake struct {
	orderErr error
	eventErr error
	order    domain.Order
	event    domain.Order
}

func (f *orderTransactionsFake) WithinTransaction(ctx context.Context, work func(context.Context, OrderWriter) error) error {
	pending := orderWrites{orderErr: f.orderErr, eventErr: f.eventErr}
	if err := work(ctx, &pending); err != nil {
		return err
	}
	f.order, f.event = pending.order, pending.event
	return nil
}

type orderWrites struct {
	orderErr error
	eventErr error
	order    domain.Order
	event    domain.Order
}

func (w *orderWrites) InsertOrder(_ context.Context, order domain.Order) error {
	if w.orderErr != nil {
		return w.orderErr
	}
	w.order = order
	return nil
}

func (w *orderWrites) InsertOrderCreated(_ context.Context, order domain.Order) error {
	if w.eventErr != nil {
		return w.eventErr
	}
	w.event = order
	return nil
}
