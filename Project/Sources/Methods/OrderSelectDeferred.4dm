//%attributes = {"invisible":true}
// Deferred current-order selection after the orders list content changed
// (btnNewOrder appends the created order with Form.orders.add()). Two
// stages, because the list box needs one cycle to absorb the new row and
// one more before a row position resolves:
//
//   stage 1 (next cycle): the current-item binding + the detail pane sync.
//   Setting the binding in the same cycle as the .add() is wiped by the
//   end-of-cycle re-render; doing it here updates 注文内容 immediately.
//   LISTBOX SELECT ROW must NOT run in this stage: the appended row is not
//   indexed yet, and the command writes Null back through the
//   currentItemSource binding (オブジェクトあるいはコレクションが想定され
//   ています on the next read of Form.selectedOrder).
//
//   stage 2 (cycle after): LISTBOX SELECT ROW by the entity's position in
//   the selection — this is what actually paints the row highlight; the
//   binding alone populates the detail pane but paints nothing.
//
// The caller runs this through CALL FORM(Current form window;
// Formula(OrderSelectDeferred); $order). Form.__selectFollowup, when set,
// receives a CALL FORM after stage 2 (capture verification hook).

#DECLARE($order : cs.OrdersEntity)

If (Form.__selectStage=Null)
	Form.__selectStage:=1
	Form.selectedOrder:=$order
	OrderSelectSync
	CALL FORM(Current form window; Formula(OrderSelectDeferred); $order)
	return
End if

Form.__selectStage:=Null
LISTBOX SELECT ROW(*; "lbOpen"; $order.indexOf(Form.orders)+1)
If (Form.__selectFollowup#Null)
	CALL FORM(Current form window; Form.__selectFollowup)
	Form.__selectFollowup:=Null
End if
