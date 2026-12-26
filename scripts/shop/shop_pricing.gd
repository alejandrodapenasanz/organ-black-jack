class_name ShopPricing
extends Resource

# JSON numbers must survive a round-trip without integer precision loss.
const MAX_EXACT_INTEGER: int = 9007199254740991

@export_range(0, 100) var repurchase_discount_percent: int = 25


func price(definition: OrganDefinition, discovered: bool) -> int:
	if definition == null or definition.base_price <= 0 or definition.base_price > MAX_EXACT_INTEGER:
		return -1
	if repurchase_discount_percent < 0 or repurchase_discount_percent > 100:
		return -1
	if not discovered or definition.rarity not in [OrganDefinition.Rarity.COMMON, OrganDefinition.Rarity.RARE]:
		return definition.base_price
	# Integer ceiling: UI and transaction call this same pricing rule.
	@warning_ignore("integer_division")
	var discounted: int = (definition.base_price * (100 - repurchase_discount_percent) + 99) / 100
	return maxi(1, discounted)

