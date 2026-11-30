// cs.OrderItemsEntity — computed attributes porting the FileMaker
// unstored calculation c価格 (数量 × 単価).

Class extends Entity

// c価格
Function get linePrice() : Integer

	return This.quantity*This.unitPrice
