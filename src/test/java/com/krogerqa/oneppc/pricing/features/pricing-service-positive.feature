Feature: Pricing Service (Azure) Automated smoke test suite
  Background:
    * configure ssl = true
    * def cassandra_utility = Java.type('com.krogerqa.oneppc.utils.CassandraUtility')
    * def cassandra_session = cassandra_utility.getCassandraSession( cassandra_db_host, 9042, cassandra_db_name,  cassandra_db_user,  cassandra_db_password )
    * def Json_Assert = Java.type('com.krogerqa.karatecentral.utilities.jsonXAssert')
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

    #Read and mock the test payload
    * table events
      | event                               | upc             | division      | store         | regularPrice  | promoPrice    | promoNFor     | maxCpnQty     | cpnNo           | referencePriceAmt | loyaltyFlag   | labelCode    | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | easCd         | promoEffectiveDate | promoExpirationDate  | itemIds            | linkedOffer   | effDate       | transactionDate | giveAllPrices |
      | 'UPSERT_PRICE_INFO'                 | '0019235703709' | '#notpresent' | '#notpresent' | 22.95         | '#notpresent' | '#notpresent' | null          | '0010000010375' | '0.0'             | null          | 'R018'       | 0             | null          | null          | 5             | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' |
      | 'UPSERT_PRICE_INFO'                 | '0019235703710' | '#notpresent' | '#notpresent' | 9.99          | 15.50         | 2             | 99            | '987654322'     | '0.0'             | null          | 'R018'       | 1             | "Y"           | "Y"           | 1             | null          | "10/22/2024"       | "01/22/2025"         | '#notpresent'      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' |
      | 'UPSERT_PRICE_INFO'                 | '0019235703711' | '#notpresent' | '#notpresent' | 7.50          | 6.50          | 1             | 99            | '987654323'     | '0.0'             | null          | 'R018'       | 0             | null          | null          | 1             | null          | "05/22/2025"       | "05/30/2025"         | '#notpresent'      | '#notpresent' | '05/10/2025'  | '#notpresent'   | '#notpresent' |
      | 'UPSERT_PRICE_INFO'                 | '0019235703711' | '#notpresent' | '#notpresent' | 8.50          | 16            | 2             | 15            | '202410221'     | '0.0'             | null          | 'R018'       | 0             | null          | null          | 1             | null          | "07/23/2025"       | "07/22/2025"         | '#notpresent'      | '#notpresent' | "06/17/2025"  | '#notpresent'   | '#notpresent' |
      | 'UPSERT_PRICE_INFO'                 | '0019235703712' | '#notpresent' | '#notpresent' | 4.5           | 8             | 2             | 99            | '987654324'     | '0.0'             | null          | 'R018'       | 0             | null          | null          | 1             | '#notpresent' | "10/22/2024"       | "01/22/2025"         | '#notpresent'      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' |
      | 'UPSERT_PRICE_INFO'                 | '0019235703712' | '#notpresent' | '#notpresent' | 6             | 5             | 1             | 50            | '202410222'     | '0.0'             | null          | 'R018'       | 0             | null          | null          | 1             | '#notpresent' | "01/23/2025"       | "02/22/2025"         | '#notpresent'      | '#notpresent' | "01/10/2025"  | '#notpresent'   | '#notpresent' |
      | 'UPSERT_PRICE_INFO'                 | '0019235703715' | '#notpresent' | '#notpresent' | 99.99         | '#notpresent' | '#notpresent' | null          | '0010000010375' | '0.0'             | null          | 'R018'       | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'      | '#notpresent' | "12/01/2025"  | '#notpresent'   | '#notpresent' |
      | 'UPSERT_PRICE_INFO'                 | '0019235703716' | '#notpresent' | '#notpresent' | 3.99          | 7             | 1             | 25            | '987654479'     | '0.0'             | null          | 'R018'       | 0             | null          | null          | 1             | '#notpresent' | "01/22/2025"       | "02/22/2025"         | '#notpresent'      | '#notpresent' | "01/01/2025"  | '#notpresent'   | '#notpresent' |
      | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | ['0019235703709']  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' |
      | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | ['0019235703710']  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' |
      | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | ['0019235703711']  | '#notpresent' | '#notpresent' | '#notpresent'   | true          |
      | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | ['0019235703712']  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' |
      | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | ['0019235703715']  | '#notpresent' | '#notpresent' | "2025-12-02"    | '#notpresent' |
      | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | ['0019235703716']  | '#notpresent' | '#notpresent' | "2025-01-22"    | '#notpresent' |

    * def payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@test_data_generator', { data: { events: events } }).final_payloads

  @smoke @regression
  Scenario: Validate Pricing service returns the correct information from a POSH regular price for the following properties "Price", "regularNFor", "orderBy", "sellBy".
    * def upc = "0019235703709"
    * def new_price = 22.95
    * def reg_expected_description = '$' + new_price.toString()
    * def division = payloads_array[0].division
    * def store = payloads_array[0].store
    * def effective_date = parser.parseDate(payloads_array[0].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[0])

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT order_by,sell_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def item_attributes_row = get[0] item_attributes_list[0:]
    * def orderBy = item_attributes_row.order_by
    * def orderBy = orderBy ? orderBy : ''
    * def orderByLowerCase = karate.lowerCase(orderBy)
    * def sellBy = item_attributes_row.sell_by
    * def sellBy = sellBy ? sellBy : ''
    * def sellByLowerCase = karate.lowerCase(sellBy)

    #Produce pricing service call and store Pricing Service response in a variable
    * def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') payloads_array[8]
    * def pricingServiceResponse = pricingServiceCall.response

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == orderByLowerCase
    And match pricingServiceResponse[0].store.sellBy == sellByLowerCase
    And match pricingServiceResponse[0].store.womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].store.feeLinksCd == "0000"
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == "0"
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == "N"
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.referenceNFor == 5
    And match pricingServiceResponse[0].store.regular.unitPrice == new_price
    And match pricingServiceResponse[0].store.regular.defaultDescription == reg_expected_description
    And match pricingServiceResponse[0].store.regular.nFor.count == 1
    And match pricingServiceResponse[0].store.regular.nFor.price == new_price

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @smoke @regression
  Scenario: Validate Pricing service returns the correct information from a POSH price with promo for the following properties "Price", "regularNFor", "orderBy", "sellBy".
    * def upc = "0019235703710"
    * def new_price = 9.99
    * def reg_expected_description = '$' + new_price.toString()
    * def promoPrice = 15.50
    * def promoNFor = 2
    * def expected_default_description =  promoNFor.toString() + ' for $' + promoPrice.toString() + "0"
    * def promo_expected_description =  promoNFor.toString() + '/$' + promoPrice.toString() + "0"
    * def promoEffective = "10/22/2024"
    * def promoExpiration = "01/22/2025"
    * def maxCpn = 99
    * def cpnNo = "987654322"

    * def division = payloads_array[1].division
    * def store = payloads_array[1].store
    * print payloads_array[1].store
    * def effective_date = parser.parseDate(payloads_array[1].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(payloads_array[1].promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(payloads_array[1].promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[1])

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT order_by,sell_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def item_attributes_row = get[0] item_attributes_list[0:]
    * def orderBy = item_attributes_row.order_by
    * def orderBy = orderBy ? orderBy : ''
    * def orderByLowerCase = karate.lowerCase(orderBy)
    * def sellBy = item_attributes_row.sell_by
    * def sellBy = sellBy ? sellBy : ''
    * def sellByLowerCase = karate.lowerCase(sellBy)

    #Produce pricing service call and store Pricing Service response in a variable
    * def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') payloads_array[9]
    * def pricingServiceResponse = pricingServiceCall.response

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == orderByLowerCase
    And match pricingServiceResponse[0].store.sellBy == sellByLowerCase
    And match pricingServiceResponse[0].store.womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].store.feeLinksCd == "0000"
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == "0"
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == "N"
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.referenceNFor == 1
    And match pricingServiceResponse[0].store.regular.unitPrice == new_price
    And match pricingServiceResponse[0].store.regular.defaultDescription == reg_expected_description
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.unit == "PER PAIR"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.denomination == "DOLLAR"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.amount == new_price
    And match pricingServiceResponse[0].store.regular.nFor.count == 1
    And match pricingServiceResponse[0].store.regular.nFor.price == new_price
    And match pricingServiceResponse[0].store.promo.unitPrice  == (promoPrice/promoNFor)
    And match pricingServiceResponse[0].store.promo.defaultDescription == expected_default_description
    And match pricingServiceResponse[0].store.promo.defaultPromoDescription == promo_expected_description
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse[0].store.promo.expirationDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == expiration_date
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse[0].store.promo.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse[0].store.promo.quantityLimit  == maxCpn
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.unit  == "PER PAIR"
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.denomination  == "DOLLAR"
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.amount  == (promoPrice/promoNFor)
    And match pricingServiceResponse[0].store.promo.nFor.count  == promoNFor
    And match pricingServiceResponse[0].store.promo.nFor.price  == promoPrice
    And match pricingServiceResponse[0].store.promo.linkedOfferCode  == cpnNo

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @smoke @regression
  Scenario: Validate Pricing service returns all active and future prices if we send "true" in the "giveAllPrices" property.

    * def upc = "0019235703711"
    * def new_price = 7.50
    * def promoPrice = 6.50
    * def promoNFor = 1
    * def promoEffective = "10/22/2024"
    * def promoExpiration = "01/22/2025"
    * def maxCpn = 99
    * def cpnNo = "987654323"

    * def secondPrice = 8.50
    * def secondPromoPrice = 16
    * def secondPromoNFor = 2
    * def secondPromoEffective = "01/23/2025"
    * def secondPromoExpiration = "02/22/2025"
    * def secondMaxCpn = 15
    * def secondCpnNo = "202410221"
    * def secondRegEffectiveDate = "01/10/2025"

    * def division = payloads_array[2].division
    * def store = payloads_array[2].store
    * def effective_date = parser.parseDate(payloads_array[2].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(payloads_array[2].promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(payloads_array[2].promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[2])

    #Produce upsert_price_info in desp for the second price
    * karate.call('classpath:com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[3])

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT order_by,sell_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def item_attributes_row = get[0] item_attributes_list[0:]
    * def orderBy = item_attributes_row.order_by
    * def orderBy = orderBy ? orderBy : ''
    * def orderByLowerCase = karate.lowerCase(orderBy)
    * def sellBy = item_attributes_row.sell_by
    * def sellBy = sellBy ? sellBy : ''
    * def sellByLowerCase = karate.lowerCase(sellBy)

    * def second_effective_date = parser.parseDate(payloads_array[3].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def second_promo_effective_date = parser.parseDate(payloads_array[3].promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def second_expiration_date = parser.parseDate(payloads_array[3].promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Produce pricing service call and store Pricing Service response in a variable
    * def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') payloads_array[10]
    * def pricingServiceResponse = pricingServiceCall.response
    * print pricingServiceResponse

    #Validations to confirm information from the FIRST price is correct in PRICING SERVICE
    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].storePrices[0].displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].storePrices[0].location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].storePrices[0].price.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].storePrices[0].orderBy == orderByLowerCase
    And match pricingServiceResponse[0].storePrices[0].sellBy == sellByLowerCase
    And match pricingServiceResponse[0].storePrices[0].womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].storePrices[0].feeLinksCd == "0000"
    And match pricingServiceResponse[0].storePrices[0].healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].storePrices[0].tareWeightCd == "0"
    And match pricingServiceResponse[0].storePrices[0].restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].storePrices[0].quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].storePrices[0].priceRequiredFlg == "N"
    And match pricingServiceResponse[0].storePrices[0].inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].storePrices[0].source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].storePrices[0].modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].storePrices[0].upcType == "BASE"
    And match pricingServiceResponse[0].storePrices[0].eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].storePrices[0].referenceNFor == 1
    And match pricingServiceResponse[0].storePrices[0].price.regular.unitPrice == new_price
    And match pricingServiceResponse[0].storePrices[0].price.regular.nFor.count == 1
    And match pricingServiceResponse[0].storePrices[0].price.regular.nFor.price == new_price
    And match pricingServiceResponse[0].storePrices[0].price.promo.unitPrice  == (promoPrice/promoNFor)
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse[0].storePrices[0].price.promo.expirationDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == expiration_date
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse[0].storePrices[0].price.promo.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse[0].storePrices[0].price.promo.quantityLimit  == maxCpn
    And match pricingServiceResponse[0].storePrices[0].price.promo.nFor.count  == promoNFor
    And match pricingServiceResponse[0].storePrices[0].price.promo.nFor.price  == promoPrice
    And match pricingServiceResponse[0].storePrices[0].price.promo.linkedOfferCode  == cpnNo

    #Validations to confirm information from the SECOND price is correct in PRICING SERVICE
    And match pricingServiceResponse[0].storePrices[1].displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].storePrices[1].location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].storePrices[1].price.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == second_effective_date
    And match pricingServiceResponse[0].storePrices[1].orderBy == orderByLowerCase
    And match pricingServiceResponse[0].storePrices[1].sellBy == sellByLowerCase
    And match pricingServiceResponse[0].storePrices[1].womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].storePrices[1].feeLinksCd == "0000"
    And match pricingServiceResponse[0].storePrices[1].healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].storePrices[1].tareWeightCd == "0"
    And match pricingServiceResponse[0].storePrices[1].restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].storePrices[1].quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].storePrices[1].priceRequiredFlg == "N"
    And match pricingServiceResponse[0].storePrices[1].inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].storePrices[1].source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].storePrices[1].modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].storePrices[1].upcType == "BASE"
    And match pricingServiceResponse[0].storePrices[1].eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].storePrices[1].referenceNFor == 1
    And match pricingServiceResponse[0].storePrices[1].price.regular.unitPrice == secondPrice
    And match pricingServiceResponse[0].storePrices[1].price.regular.nFor.count == 1
    And match pricingServiceResponse[0].storePrices[1].price.regular.nFor.price == secondPrice
    And match pricingServiceResponse[0].storePrices[1].price.promo.unitPrice  == (secondPromoPrice/secondPromoNFor)
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse[0].storePrices[1].price.promo.expirationDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == second_expiration_date
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse[0].storePrices[1].price.promo.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == second_promo_effective_date
    And match pricingServiceResponse[0].storePrices[1].price.promo.quantityLimit  == secondMaxCpn
    And match pricingServiceResponse[0].storePrices[1].price.promo.nFor.count  == secondPromoNFor
    And match pricingServiceResponse[0].storePrices[1].price.promo.nFor.price  == secondPromoPrice
    And match pricingServiceResponse[0].storePrices[1].price.promo.linkedOfferCode  == secondCpnNo

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @smoke @regression
  Scenario: Validate Pricing service returns the correct ONLY the current price if we send "false" in the "giveAllPrices" property.

    * def upc = "0019235703712"
    * def new_price = 4.5
    * def promoPrice = 8
    * def promoNFor = 2
    * def promoEffective = "10/22/2024"
    * def promoExpiration = "01/22/2025"
    * def maxCpn = 99
    * def cpnNo = "987654324"

    * def secondPrice = 6
    * def secondPromoPrice = 5
    * def secondPromoNFor = 1
    * def secondPromoEffective = "01/23/2025"
    * def secondPromoExpiration = "02/22/2025"
    * def secondMaxCpn = 50
    * def secondCpnNo = "202410222"
    * def secondRegEffectiveDate = "01/10/2025"

    * def division = payloads_array[4].division
    * def store = payloads_array[4].store
    * def effective_date = parser.parseDate(payloads_array[4].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(payloads_array[4].promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(payloads_array[4].promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[4])

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT order_by,sell_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def item_attributes_row = get[0] item_attributes_list[0:]
    * def orderBy = item_attributes_row.order_by
    * def orderBy = orderBy ? orderBy : ''
    * def orderByLowerCase = karate.lowerCase(orderBy)
    * def sellBy = item_attributes_row.sell_by
    * def sellBy = sellBy ? sellBy : ''
    * def sellByLowerCase = karate.lowerCase(sellBy)

    #Produce upsert_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[5])

    #Produce pricing service call and store Pricing Service response in a variable
    * def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') payloads_array[11]
    * def pricingServiceResponse = pricingServiceCall.response

    #Validations to confirm information from the FIRST price is correct in PRICING SERVICE
    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == orderByLowerCase
    And match pricingServiceResponse[0].store.sellBy == sellByLowerCase
    And match pricingServiceResponse[0].store.womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].store.feeLinksCd == "0000"
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == "0"
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == "N"
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.referenceNFor == 1
    And match pricingServiceResponse[0].store.regular.unitPrice == new_price
    And match pricingServiceResponse[0].store.regular.nFor.count == 1
    And match pricingServiceResponse[0].store.regular.nFor.price == new_price
    And match pricingServiceResponse[0].store.promo.unitPrice  == (promoPrice/promoNFor)
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse[0].store.promo.expirationDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == expiration_date
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse[0].store.promo.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse[0].store.promo.quantityLimit  == maxCpn
    And match pricingServiceResponse[0].store.promo.nFor.count  == promoNFor
    And match pricingServiceResponse[0].store.promo.nFor.price  == promoPrice
    And match pricingServiceResponse[0].store.promo.linkedOfferCode  == cpnNo
    And match pricingServiceResponse[1] == '#notpresent'
    And match pricingServiceResponse[0].store[1] == '#notpresent'

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @smoke @regression
  Scenario: Validate Pricing service returns a future regular price if we send a transaction date in the future.

    #Read and mock the test payload
    * def upc = "0019235703715"
    * def new_price = 99.99
    * def regular_effective_date = "12/01/2025"
    * def transaction_date = "2025-12-02"

    * def division = payloads_array[6].division
    * def store = payloads_array[6].store
    * def effective_date = parser.parseDate(payloads_array[6].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[6])

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT order_by,sell_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def item_attributes_row = get[0] item_attributes_list[0:]
    * def orderBy = item_attributes_row.order_by
    * def orderBy = orderBy ? orderBy : ''
    * def orderByLowerCase = karate.lowerCase(orderBy)
    * def sellBy = item_attributes_row.sell_by
    * def sellBy = sellBy ? sellBy : ''
    * def sellByLowerCase = karate.lowerCase(sellBy)

    #Produce pricing service call and store Pricing Service response in a variable
    * def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') payloads_array[12]
    * def pricingServiceResponse = pricingServiceCall.response

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == orderByLowerCase
    And match pricingServiceResponse[0].store.sellBy == sellByLowerCase
    And match pricingServiceResponse[0].store.womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].store.feeLinksCd == "0000"
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == "0"
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == "N"
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.referenceNFor == 1
    And match pricingServiceResponse[0].store.regular.unitPrice == new_price
    And match pricingServiceResponse[0].store.regular.nFor.count == 1
    And match pricingServiceResponse[0].store.regular.nFor.price == new_price

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @smoke @regression
  Scenario: Validate Pricing service returns a future promo price if we send a transaction date in the future.
    #Read and mock the test payload
    * def upc = "0019235703716"
    * def new_price = 3.99
    * def regular_effective_date = "01/01/2025"
    * def promoPrice = 7
    * def promoNFor = 1
    * def promoEffective = "01/22/2025"
    * def promoExpiration = "02/22/2025"
    * def transaction_date = "2025-01-22"
    * def maxCpn = 25
    * def cpnNo = "987654479"

    * def division = payloads_array[7].division
    * def store = payloads_array[7].store
    * def effective_date = parser.parseDate(payloads_array[7].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(payloads_array[7].promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(payloads_array[7].promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[7])

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT order_by,sell_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def item_attributes_row = get[0] item_attributes_list[0:]
    * def orderBy = item_attributes_row.order_by
    * def orderBy = orderBy ? orderBy : ''
    * def orderByLowerCase = karate.lowerCase(orderBy)
    * def sellBy = item_attributes_row.sell_by
    * def sellBy = sellBy ? sellBy : ''
    * def sellByLowerCase = karate.lowerCase(sellBy)

    #Produce pricing service call and store Pricing Service response in a variable
    * def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') payloads_array[13]
    * def pricingServiceResponse = pricingServiceCall.response

    #Validations of Pricing Service response
    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == orderByLowerCase
    And match pricingServiceResponse[0].store.sellBy == sellByLowerCase
    And match pricingServiceResponse[0].store.womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].store.feeLinksCd == "0000"
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == "0"
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == "N"
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse[0].store.referenceNFor == 1
    And match pricingServiceResponse[0].store.regular.unitPrice == new_price
    And match pricingServiceResponse[0].store.regular.nFor.count == 1
    And match pricingServiceResponse[0].store.regular.nFor.price == new_price
    And match pricingServiceResponse[0].store.promo.unitPrice  == (promoPrice/promoNFor)
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse[0].store.promo.expirationDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == expiration_date
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse[0].store.promo.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse[0].store.promo.quantityLimit  == maxCpn
    And match pricingServiceResponse[0].store.promo.nFor.count  == promoNFor
    And match pricingServiceResponse[0].store.promo.nFor.price  == promoPrice
    And match pricingServiceResponse[0].store.promo.linkedOfferCode  == cpnNo

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})