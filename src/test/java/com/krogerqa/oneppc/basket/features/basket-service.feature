Feature: Basket Service consumer

  Background:

  @validate_basket_response
  Scenario: validate DESP message based on the store_prices table
    * def actualBasketResponse = actualResponse
    * def expectedBasketResponse = expectedResponse

     #Assertions Basket Response
    Then assert actualBasketResponse.loyaltyCard == expectedBasketResponse.loyaltyCard
    Then assert actualBasketResponse.totalOrderRegularPrice == expectedBasketResponse.totalOrderRegularPrice
    Then assert actualBasketResponse.basketDiscount == expectedBasketResponse.basketDiscount
    Then assert actualBasketResponse.totalYellowTagDiscount == expectedBasketResponse.totalYellowTagDiscount
    Then assert actualBasketResponse.totalItemDiscount == expectedBasketResponse.totalItemDiscount
    Then assert actualBasketResponse.totalSavings == expectedBasketResponse.totalSavings
    Then assert actualBasketResponse.orderTotal == expectedBasketResponse.orderTotal
    Then match actualBasketResponse.items contains expectedBasketResponse.items
    * def orderCoupons = expectedBasketResponse.orderCoupons != null ? expectedBasketResponse.orderCoupons : '#notpresent'
    Then match actualBasketResponse.orderCoupons contains orderCoupons
    * def promoCodes = expectedBasketResponse.promoCodes != null ? expectedBasketResponse.promoCodes : '#notpresent'
    Then match actualBasketResponse.promoCodes contains promoCodes
    * def rejectedCpns = expectedBasketResponse.rejectedCoupons != null ? expectedBasketResponse.rejectedCoupons : '#notpresent'
    Then match actualBasketResponse.rejectedCoupons contains rejectedCpns