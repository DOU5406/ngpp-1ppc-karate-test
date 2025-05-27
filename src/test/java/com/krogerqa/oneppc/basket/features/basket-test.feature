Feature: basket service
  Background:
    * def scenarios_array = read('classpath:com/krogerqa/oneppc/data/basket_service_testcases.json')

  @smoke @regression
  Scenario Outline: <scenario>
    * def payload = scenarios_array[<id>].basketInput
    * def expected_response = scenarios_array[<id>].basketOutput
    * def events = scenarios_array[<id>].data
    * def delete_events = scenarios_array[<id>].deleteData

    Given karate.log(events)

    #Create TestData Basket
    * karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@basket_test_data_generator', { events: events })

    #Basket Service Call
    When def actual_response = karate.call('classpath:com/krogerqa/oneppc/basket/features/inquiry-basket-service.feature', payload)
    Then match actual_response.responseStatus == <statusCode>

    #Validate Basket Response
    Then karate.call('basket-service.feature@validate_basket_response', {"actualResponse": actual_response.response, "expectedResponse": expected_response})

    #Delete Created Test Data
    * def events = scenarios_array[<id>].deleteData
    And karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@basket_test_data_generator', { events: delete_events })

    Examples:
      | scenario                                                                                                                                 | id | statusCode |
      | Validate Single Regular Local Item OrderBy:Unit & SellBy:Unit ordered by Quantity                                                        | 0  | 200        |
      | Validate Single Regular Local Item OrderBy:Weight & SellBy:Weight ordered by Quantity                                                    | 1  | 200        |
      | Validate Regular Local Item OrderBy:Weight & SellBy Weight in Basket Service ordered by Weight                                           | 2  | 200        |
      | Validate Regular Local Item OrderBy Unit & SellBy Weight in Basket Service ordered by Weight                                             | 3  | 200        |
      | Validate Regular Local Item OrderBy Unit & SellBy Weight in Basket Service ordered by Quantity                                           | 4  | 200        |
      | Validate Basket Service return correct response for a Store Regular price with CallPXE False                                             | 8  | 200        |
      | Validate Basket Service return correct response for a Store Promo price (NET_VALUE)                                                      | 9  | 200        |
      | Validate Basket Service return correct response for a Store price with an EPC INSERT_REGULAR                                             | 10 | 200        |
      | Validate Basket Service return correct response for a SPA_EPC_NETVALUE_CREATE                                                            | 11 | 200        |
      | Validate Basket Service return correct response for a SPA_EPC_NETVALUE_MODIFY                                                            | 12 | 200        |


  @regression
  Scenario Outline: <scenario>
    * def payload = scenarios_array[<id>].basketInput
    * def expected_response = scenarios_array[<id>].basketOutput
    * def events = scenarios_array[<id>].data
    * def delete_events = scenarios_array[<id>].deleteData

    Given karate.log(events)

    #Create TestData Basket
    * karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@basket_test_data_generator', { events: events })

    #Basket Service Call
    When def actual_response = karate.call('classpath:com/krogerqa/oneppc/basket/features/inquiry-basket-service.feature', payload)

    #Validate Basket Response
    Then karate.call('basket-service.feature@validate_basket_response', {"actualResponse": actual_response.response, "expectedResponse": expected_response})

    #Delete Created Test Data
    And karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@basket_test_data_generator', { events: delete_events })

    Examples:
      | scenario                                                                             | id | statusCode |
      | Price overwritten when item on regular retail, Unit/Unit and price required flag set | 5  | 200        |
      | Item on regular retail, Unit/Weight ordered by quantity and weight                   | 6  | 200        |
      | Validate item Unit/Unit on regular price for regional [callPXE]                      | 7  | 200        |
#      | Validate an Item Level Barcode offer is applied for each White Tag Item              | 13 | 200        |
#      | Validate an Item Level Barcode offer is applied for different Items                                                                                                  | 14 | 200        |
#      | Validate an Item Level and Order Level barcode offer are applied correctly                                                                                           | 15 | 200        |
#      | Validate Basket Services does not gives negative price for a price override with an Item coupon                                                                      | 16 | 200        |
#      | Validate Basket Services does not gives negative price for a price override with an Order coupon                                                                     | 17 | 200        |
#      | Validate an Item Level and Order Level Barcode offer are applied correctly for a Regional Price                                                                      | 18 | 200        |
#      | Validate Item Level Barcode Offer is redeem only 3 times                                                                                                             | 19 | 200        |
#      | Validate Multiple BOGO Items with price override does not give BOGO promotion                                                                                        | 20 | 200        |
#      | Validate Multiple BOGO Items with price override does not give bogo promotion and one without price override gives bogo promotion                                    | 21 | 200        |
#      | Validate  BOGO Items sell by Weight with price override does not give bogo promotion                                                                                 | 22 | 200        |
#      | Validate  BOGO Items sell by Weight and sell by unit with price override does not give bogo promotion                                                                | 23 | 200        |
#      | Three Different Items with same mustBuy OfferCode with WQTE label should apply Offer                                                                                 | 24 | 200        |
#      | Validate 2 different Items with same MustBuy OfferCode                                                                                                               | 25 | 200        |
#      | Order 1 Item with quantity to get MustBuy OfferCode                                                                                                                  | 26 | 200        |
#      | Validate Basket Service return correct response for a Store Promo price (CENTS_OFF)                                                                                  | 27 | 200        |
#      | Validate Basket Service return correct response for a Store Promo price (PERCENT_OFF)                                                                                | 28 | 200        |
#      | Validate Basket Service return correct response for a Store Promo price (BOGO)                                                                                       | 29 | 200        |
#      | Validate Basket Service return correct response for a Store price with an EPC INSERT_PROMO                                                                           | 30 | 200        |
#      | PXE: PXE: Validate Promo Code and multiple couponNumbers are being retrieved correctly                                                                               | 31 | 200        |
#      | PXE: Validate Promo Code and couponNumber being retrieved correctly                                                                                                  | 32 | 200        |
#      | PXE: Validate PromoCode is Retrieving Correctly for CX$10ORDER                                                                                                       | 33 | 200        |
#      | PXE: Validate PromoCode is Retrieving Correctly for CXFREEDELIVERY"                                                                                                  | 34 | 200        |
#      | Rejected Coupons Verify that error displays as Rejected coupon when coupon redemption would result in the basket total going below 0                                 | 35 | 200        |
#      | Verify that error when purchased item matches the Coupon reward type, When coupon is for Frozen and Basket item is Beef using Barcode NO MATCHING ITEM FOUND FOR CPN | 36 | 200        |
#      | Verify that coupon redemption that would result in the basket total going below 0 displays an Error with Rejected coupon CPN AMOUNT EXCEEDS TOTAL ORDER.             | 37 | 200        |
#      | Verify error is shown when the customer meets the purchase requirement. Error with Rejected coupon CPN AMOUNT EXCEEDS TOTAL ORDER. CPN VALUE EXCEEDS BASKET VALUE    | 38 | 200        |
#      | Verify error is shown when basket spend is less than the coupon requirement when override price. Error with Rejected couponADDT'L SPEND NEEDED FOR ORDER CPN         | 39 | 200        |
#      | Verify error is shown when the customer has not enough points. Error with Rejected coupon ADDT'L POINTS NEEDED FOR CPN                                               | 40 | 200        |
#      | Verify error is shown when customer scans two identical coupons that only one of them applies. Error with Rejected coupon DUPLICATE CPN IN ORDER                     | 41 | 200        |
#      | Regional - Validate that if Base is queried, and record in BaseTrailer Exists it should return Base Item Data                                                        | 42 | 200        |
#      | Regional - Validate that if trailer is queried, and record in BaseTrailer Exists it should return Base Item Data                                                     | 43 | 200        |
#      | Regional - Validate that if trailer is queried, and record in BaseTrailer Exists it should return Base Item Data with multiple items                                 | 44 | 200        |
#      | Regional - Validate that if trailer is queried and base is queried and baseTrailer Record exists, should return both prices                                          | 45 | 200        |
#      | Regional - Validate that if trailer is queried and base is queried and baseTrailer Record does not exists, should return just base price                             | 46 | 206        |
#      | Regional - Verify that if Trailer - Base record exists, but base prices does not exists basket should throw a 204                                                    | 47 | 204        |
#      | Order 3 Different Items with same mustBuy OfferCode different quantities                                                                                             | 48 | 200        |
#      | Order 3 different items quantity 1 same offerCode, MustBuy is Buy 4 for 12                                                                                           | 49 | 200        |
#      | Order 2 different items same offerCode, MustBuy is Buy 4 for 12                                                                                                      | 50 | 200        |
#      | Order 1 Same Items with quantity 4 with MustBuy Buy 4 for 12                                                                                                         | 51 | 200        |
#      | Order with 2 items same Must Buy different linkedOfferCode should not apply offer                                                                                    | 52 | 200        |
#      | Validate Percent Off is applied to an item with OrderBy and SellBy Unit/Unit                                                                                         | 53 | 200        |
#      | Validate Percent Off is applied to an item with OrderBy and SellBy Unit/Weight                                                                                       | 54 | 200        |
#      | Validate Percent Off is applied to an item with OrderBy and SellBy Weight/Weight                                                                                     | 55 | 200        |
#      | Validate Percent Off is applied to different items with different Percent Off promo each                                                                             | 56 | 200        |

      #Marked as maintenance but should be Smoke
      #| Validate Basket Service return correct response for a Regional Regular price                                                                                         | 7  | 200        |
