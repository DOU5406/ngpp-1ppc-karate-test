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
    * def actualItems = actualBasketResponse.items != null ? actualBasketResponse.items : '#notpresent'
    Then match expectedBasketResponse.items contains actualItems
    * def orderCoupons = actualBasketResponse.orderCoupons != null ? actualBasketResponse.orderCoupons : '#notpresent'
    Then match expectedBasketResponse.orderCoupons contains orderCoupons
    * def promoCodes = actualBasketResponse.promoCodes != null ? actualBasketResponse.promoCodes : '#notpresent'
    Then match expectedBasketResponse.promoCodes contains promoCodes
    * def rejectedCpns = actualBasketResponse.rejectedCoupons != null ? actualBasketResponse.rejectedCoupons : '#notpresent'
    Then match expectedBasketResponse.rejectedCoupons contains rejectedCpns