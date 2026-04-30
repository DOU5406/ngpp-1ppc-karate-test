Feature: Pricing Service (Azure) for store pricing validations
  Background:
    * configure ssl = true
    * def cassandra_utility = Java.type('com.krogerqa.oneppc.utils.CassandraUtility')
    * def cassandra_session = cassandra_utility.getCassandraSession( cassandra_db_host, 9042, cassandra_db_name,  cassandra_db_user,  cassandra_db_password )
    * def Json_Assert = Java.type('com.krogerqa.karatecentral.utilities.jsonXAssert')
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')
    * configure retry = { count: 3, interval: 500 }
    * def posh_feature_path = 'classpath:/com/krogerqa/oneppc/posh/features/'
    * def pricing_feature_path = 'classpath:/com/krogerqa/oneppc/pricing/features/'

  @regression
  Scenario: Validate store pricing for an Weight/Weight item
    * table events
      | event               | upc             | store         | regularPrice  | referencePriceAmt | maxCpnQty     | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | twoTierEligibleFlag | itemIds           | division      | item_id         | sell_by       | order_by      |
      | 'DELETE_PRICE_INFO' | '2025071500003' | '00383'       | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' |
      | 'DELETE_ITEM_ATTR'  | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '#notpresent' | '2025071500003' | '#notpresent' | '#notpresent' |
      | 'UPSERT_ITEM_ATTR'  | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '#notpresent' | '2025071500003' | 'weight'      | 'weight'      |
      | 'UPSERT_PRICE_INFO' | '2025071500003' | '00383'       | 11.11         | '9.0'             | null          | null          | 'R014'        | 0             | null          | null          | 1             | 'Y'                 | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' |
      | 'PRICING_SERVICE'   | '#notpresent'   | '00383'       | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | ['2025071500003'] | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' |

    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def delete_item_attr = payloads_array[1]
    * def upsert_item_attr = payloads_array[2]
    * def upsert_price_info_payload = payloads_array[3]
    * def pricing_svc_payload = payloads_array[4]

    * def upc = upsert_price_info_payload.upc
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_item_attr, upsert_item_attr] })

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

  @smoke @regression
  Scenario: Validate store pricing for regular price details
    * table events
      | event               | upc             | regularPrice  | maxCpnQty     | cpnNo           | referencePriceAmt | labelCode     | untFtrAm      | referenceNFor | twoTierEligibleFlag | division      | store   | itemIds           |
      | 'DELETE_PRICE_INFO' | '0019235703709' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '014'         | '00406' | '#notpresent'     |
      | 'UPSERT_PRICE_INFO' | '0019235703709' | 22.95         | null          | '0010000010375' | '10.0'            | 'R014'        | 0             | 5             | 'Y'                 | '014'         | '00406' | '#notpresent'     |
      | 'PRICING_SERVICE'   | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent' | '00406' | ['0019235703709'] |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_payload = payloads_array[0]
    * def upsert_price_info_payload = payloads_array[1]
    * def pricing_svc_payload = payloads_array[2]
    * def upc = upsert_price_info_payload.upc
    * def new_price = upsert_price_info_payload.regularPrice
    * def reg_expected_description = '$' + new_price.toString()
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info_payload, upsert_price_info_payload] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]

    Then match pricingServiceResponse.itemId == upc
    And match pricingServiceResponse.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse.store.orderBy == orderByLowerCase
    And match pricingServiceResponse.store.sellBy == sellByLowerCase
    And match pricingServiceResponse.store.womenInfantChildFlg == "N"
    And match pricingServiceResponse.store.feeLinksCd == "0000"
    And match pricingServiceResponse.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse.store.tareWeightCd == "0"
    And match pricingServiceResponse.store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse.store.priceRequiredFlg == "N"
    And match pricingServiceResponse.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.store.upcType == "BASE"
    And match pricingServiceResponse.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse.store.referenceNFor == 5
    And match pricingServiceResponse.store.regular.unitPrice == new_price
    And match pricingServiceResponse.store.regular.defaultDescription == reg_expected_description
    And match pricingServiceResponse.store.regular.nFor.count == 1
    And match pricingServiceResponse.store.regular.nFor.price == new_price
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info_payload] })

  @smoke @regression
  Scenario: Validate store pricing linked to cpn offer and promotional price details
    * table events
      | event               | upc             | regularPrice  | promoPrice    | promoNFor     | maxCpnQty     | cpnNo         | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | easCd         | promoEffectiveDate | promoExpirationDate | division      | store   | itemIds           |
      | 'DELETE_PRICE_INFO' | '0019235703710' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '014'         | '00406' | '#notpresent'     |
      | 'UPSERT_PRICE_INFO' | '0019235703710' | 9.99          | 15.50         | 2             | 99            | '987654322'   | '0.0'             | null          | 'R018'        | 1             | "Y"           | "Y"           | 1             | null          | "10/22/2024"       | "01/22/2025"        | '014'         | '00406' | '#notpresent'     |
      | 'PRICING_SERVICE'   | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '00406' | ['0019235703710'] |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_payload = payloads_array[0]
    * def upsert_price_info_payload = payloads_array[1]
    * def pricing_svc_payload = payloads_array[2]
    * def upc = upsert_price_info_payload.upc
    * def new_price = upsert_price_info_payload.regularPrice
    * def reg_expected_description = '$' + new_price.toString()
    * def promoPrice = upsert_price_info_payload.promoPrice
    * def promoNFor = upsert_price_info_payload.promoNFor
    * def expected_default_description =  promoNFor.toString() + ' for $' + promoPrice.toString() + "0"
    * def promo_expected_description =  promoNFor.toString() + '/$' + promoPrice.toString() + "0"
    * def promoEffective = upsert_price_info_payload.promoEffectiveDate
    * def promoExpiration = upsert_price_info_payload.promoExpirationDate
    * def maxCpn = upsert_price_info_payload.maxCpnQty
    * def cpnNo = upsert_price_info_payload.cpnNo
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info_payload, upsert_price_info_payload] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]

    Then match pricingServiceResponse.itemId == upc
    And match pricingServiceResponse.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse.store.orderBy == orderByLowerCase
    And match pricingServiceResponse.store.sellBy == sellByLowerCase
    And match pricingServiceResponse.store.womenInfantChildFlg == "N"
    And match pricingServiceResponse.store.feeLinksCd == "0000"
    And match pricingServiceResponse.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse.store.tareWeightCd == "0"
    And match pricingServiceResponse.store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse.store.priceRequiredFlg == "N"
    And match pricingServiceResponse.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.store.upcType == "BASE"
    And match pricingServiceResponse.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse.store.referenceNFor == 1
    And match pricingServiceResponse.store.regular.unitPrice == new_price
    And match pricingServiceResponse.store.regular.defaultDescription == reg_expected_description
    And match pricingServiceResponse.store.regular.equivalizedPriceUnit.unit == "PER PAIR"
    And match pricingServiceResponse.store.regular.equivalizedPriceUnit.denomination == "DOLLAR"
    And match pricingServiceResponse.store.regular.equivalizedPriceUnit.amount == new_price
    And match pricingServiceResponse.store.regular.nFor.count == 1
    And match pricingServiceResponse.store.regular.nFor.price == new_price
    And match pricingServiceResponse.store.promo.unitPrice  == (promoPrice/promoNFor)
    And match pricingServiceResponse.store.promo.defaultDescription == expected_default_description
    And match pricingServiceResponse.store.promo.defaultPromoDescription == promo_expected_description
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse.store.promo.expirationDate, "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == expiration_date
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse.store.promo.effectiveDate, "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse.store.promo.quantityLimit  == maxCpn
    And match pricingServiceResponse.store.promo.equivalizedPriceUnit.unit  == "PER PAIR"
    And match pricingServiceResponse.store.promo.equivalizedPriceUnit.denomination  == "DOLLAR"
    And match pricingServiceResponse.store.promo.equivalizedPriceUnit.amount  == (promoPrice/promoNFor)
    And match pricingServiceResponse.store.promo.nFor.count  == promoNFor
    And match pricingServiceResponse.store.promo.nFor.price  == promoPrice
    And match pricingServiceResponse.store.promo.linkedOfferCode  == cpnNo
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info_payload] })

  @smoke @regression
  Scenario: Validate the "giveAllPrices" = true returns all the active and future store prices
    * table events
      | event               | upc             | store   | regularPrice  | promoPrice    | promoNFor     | maxCpnQty     | cpnNo         | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | easCd         | promoEffectiveDate | promoExpirationDate | effDate       | itemIds           | giveAllPrices | division      |
      | 'DELETE_PRICE_INFO' | '0019235703711' | '00406' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '#notpresent'     | '#notpresent' | '014'         |
      | 'UPSERT_PRICE_INFO' | '0019235703711' | '00406' | 7.50          | 6.50          | 1             | 99            | '987654323'   | '0.0'             | null          | 'R018'        | 0             | null          | null          | 1             | null          | "05/22/2025"       | "05/30/2025"        | '05/10/2025'  | '#notpresent'     | '#notpresent' | '014'         |
      | 'UPSERT_PRICE_INFO' | '0019235703711' | '00406' | 8.50          | 16            | 2             | 15            | '202410221'   | '0.0'             | null          | 'R018'        | 0             | null          | null          | 1             | null          | "07/23/2026"       | "07/22/2026"        | "06/17/2026"  | '#notpresent'     | '#notpresent' | '014'         |
      | 'PRICING_SERVICE'   | '#notpresent'   | '00406' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | ['0019235703711'] | true          | '014'         |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_payload = payloads_array[0]
    * def upsert_price_info_payload = payloads_array[1]
    * def new_upsert_price_info_payload = payloads_array[2]
    * def pricing_svc_payload = payloads_array[3]

    * def upc = upsert_price_info_payload.upc
    * def new_price = upsert_price_info_payload.regularPrice
    * def promoPrice = upsert_price_info_payload.promoPrice
    * def promoNFor = upsert_price_info_payload.promoNFor
    * def promoEffective = upsert_price_info_payload.promoEffectiveDate
    * def promoExpiration = upsert_price_info_payload.promoExpirationDate
    * def maxCpn = upsert_price_info_payload.maxCpnQty
    * def cpnNo = upsert_price_info_payload.cpnNo
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    * def secondPrice = new_upsert_price_info_payload.regularPrice
    * def secondPromoPrice = new_upsert_price_info_payload.promoPrice
    * def secondPromoNFor = new_upsert_price_info_payload.promoNFor
    * def secondPromoEffective = new_upsert_price_info_payload.promoEffectiveDate
    * def secondPromoExpiration = new_upsert_price_info_payload.promoExpirationDate
    * def secondMaxCpn = new_upsert_price_info_payload.maxCpnQty
    * def secondCpnNo = new_upsert_price_info_payload.cpnNo
    * def second_effective_date = parser.parseDate(new_upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def second_promo_effective_date = parser.parseDate(new_upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def second_promo_expiration_date = parser.parseDate(new_upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info_payload, upsert_price_info_payload, new_upsert_price_info_payload] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]

    #Validations to confirm information from the FIRST price is correct in PRICING SERVICE
    Then match pricingServiceResponse.itemId == upc
    And match pricingServiceResponse.storePrices[0].displayTemplate == "WhiteTag"
    And match pricingServiceResponse.storePrices[0].location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.storePrices[0].price.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse.storePrices[0].orderBy == orderByLowerCase
    And match pricingServiceResponse.storePrices[0].sellBy == sellByLowerCase
    And match pricingServiceResponse.storePrices[0].womenInfantChildFlg == "N"
    And match pricingServiceResponse.storePrices[0].feeLinksCd == "0000"
    And match pricingServiceResponse.storePrices[0].healthSavingAccountFlag == "N"
    And match pricingServiceResponse.storePrices[0].tareWeightCd == "0"
    And match pricingServiceResponse.storePrices[0].restrictedSaleItemCd == "00"
    And match pricingServiceResponse.storePrices[0].quantityRequiredFlg == "N"
    And match pricingServiceResponse.storePrices[0].priceRequiredFlg == "N"
    And match pricingServiceResponse.storePrices[0].inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.storePrices[0].source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.storePrices[0].modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.storePrices[0].upcType == "BASE"
    And match pricingServiceResponse.storePrices[0].eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse.storePrices[0].referenceNFor == 1
    And match pricingServiceResponse.storePrices[0].price.regular.unitPrice == new_price
    And match pricingServiceResponse.storePrices[0].price.regular.nFor.count == 1
    And match pricingServiceResponse.storePrices[0].price.regular.nFor.price == new_price
    And match pricingServiceResponse.storePrices[0].price.promo.unitPrice  == (promoPrice/promoNFor)
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse.storePrices[0].price.promo.expirationDate, "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == promo_expiration_date
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse.storePrices[0].price.promo.effectiveDate, "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse.storePrices[0].price.promo.quantityLimit  == maxCpn
    And match pricingServiceResponse.storePrices[0].price.promo.nFor.count  == promoNFor
    And match pricingServiceResponse.storePrices[0].price.promo.nFor.price  == promoPrice
    And match pricingServiceResponse.storePrices[0].price.promo.linkedOfferCode  == cpnNo
    And match pricingServiceResponse.storePrices[0].labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.storePrices[0].twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag

    #Validations to confirm information from the SECOND price is correct in PRICING SERVICE
    And match pricingServiceResponse.storePrices[1].displayTemplate == "WhiteTag"
    And match pricingServiceResponse.storePrices[1].location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.storePrices[1].price.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == second_effective_date
    And match pricingServiceResponse.storePrices[1].orderBy == orderByLowerCase
    And match pricingServiceResponse.storePrices[1].sellBy == sellByLowerCase
    And match pricingServiceResponse.storePrices[1].womenInfantChildFlg == "N"
    And match pricingServiceResponse.storePrices[1].feeLinksCd == "0000"
    And match pricingServiceResponse.storePrices[1].healthSavingAccountFlag == "N"
    And match pricingServiceResponse.storePrices[1].tareWeightCd == "0"
    And match pricingServiceResponse.storePrices[1].restrictedSaleItemCd == "00"
    And match pricingServiceResponse.storePrices[1].quantityRequiredFlg == "N"
    And match pricingServiceResponse.storePrices[1].priceRequiredFlg == "N"
    And match pricingServiceResponse.storePrices[1].inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.storePrices[1].source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.storePrices[1].modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.storePrices[1].upcType == "BASE"
    And match pricingServiceResponse.storePrices[1].eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse.storePrices[1].referenceNFor == 1
    And match pricingServiceResponse.storePrices[1].price.regular.unitPrice == secondPrice
    And match pricingServiceResponse.storePrices[1].price.regular.nFor.count == 1
    And match pricingServiceResponse.storePrices[1].price.regular.nFor.price == secondPrice
    And match pricingServiceResponse.storePrices[1].price.promo.unitPrice  == (secondPromoPrice/secondPromoNFor)
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse.storePrices[1].price.promo.expirationDate, "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == second_promo_expiration_date
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse.storePrices[1].price.promo.effectiveDate, "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == second_promo_effective_date
    And match pricingServiceResponse.storePrices[1].price.promo.quantityLimit  == secondMaxCpn
    And match pricingServiceResponse.storePrices[1].price.promo.nFor.count  == secondPromoNFor
    And match pricingServiceResponse.storePrices[1].price.promo.nFor.price  == secondPromoPrice
    And match pricingServiceResponse.storePrices[1].price.promo.linkedOfferCode  == secondCpnNo
    And match pricingServiceResponse.storePrices[1].labelCode == new_upsert_price_info_payload.labelCode
    And match pricingServiceResponse.storePrices[1].twoTierEligibleFlag == new_upsert_price_info_payload.twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info_payload] })

  @smoke @regression
  Scenario: Validate "giveAllPrices" = false returns only current store price
    * table events
      | event               | upc             | division | store   | regularPrice  | promoPrice    | promoNFor     | maxCpnQty     | cpnNo         | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | easCd         | promoEffectiveDate                | promoExpirationDate               | effDate                           | itemIds           | transactionDate                   | giveAllPrices |
      | 'DELETE_PRICE_INFO' | '0019235703712' | '014'    | '00406' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                     | '#notpresent'                     | '014'             | '#notpresent'                     | '#notpresent' |
      | 'UPSERT_PRICE_INFO' | '0019235703712' | '014'    | '00406' | 4.5           | 8             | 2             | 99            | '987654324'   | '0.0'             | null          | 'R018'        | 0             | null          | null          | 1             | '#notpresent' | parser.getDate("MM/dd/yyyy", -30) | parser.getDate("MM/dd/yyyy", -15) | parser.getDate("MM/dd/yyyy", -30) | '014'             | '#notpresent'                     | '#notpresent' |
      | 'UPSERT_PRICE_INFO' | '0019235703712' | '014'    | '00406' | 6             | 5             | 1             | 50            | '202410222'   | '0.0'             | null          | 'R018'        | 0             | null          | null          | 1             | '#notpresent' | parser.getDate("MM/dd/yyyy", -14) | parser.getDate("MM/dd/yyyy", 30)  | parser.getDate("MM/dd/yyyy", -14) | '014'             | '#notpresent'                     | '#notpresent' |
      | 'PRICING_SERVICE'   | '#notpresent'   | '014'    | '00406' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                     | '#notpresent'                     | ['0019235703712'] | parser.getDate("yyyy-MM-dd", -13) | false         |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_payload = payloads_array[0]
    * def upsert_price_info_payload = payloads_array[1]
    * def new_upsert_price_info_payload = payloads_array[2]
    * def pricing_svc_payload = payloads_array[3]

    * def upc = upsert_price_info_payload.upc
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def second_price = new_upsert_price_info_payload.regularPrice
    * def second_nfor = +new_upsert_price_info_payload.regularNFor
    * def second_reference_nfor = +new_upsert_price_info_payload.referenceNFor
    * def second_promo_price = new_upsert_price_info_payload.promoPrice
    * def second_promo_nfor = new_upsert_price_info_payload.promoNFor
    * def second_promo_effective = parser.parseDate(new_upsert_price_info_payload.promoEffectiveDate, "yyyy-MM-dd")
    * def second_promo_expiration = parser.parseDate(new_upsert_price_info_payload.promoExpirationDate, "yyyy-MM-dd")
    * def second_max_cpn = new_upsert_price_info_payload.maxCpnQty
    * def second_cpn_no = new_upsert_price_info_payload.cpnNo
    * def second_effective_date = parser.parseDate(new_upsert_price_info_payload.effDate, "yyyy-MM-dd")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info_payload, upsert_price_info_payload, new_upsert_price_info_payload] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]

    #Validations to confirm information from the FIRST price is correct in PRICING SERVICE
    Then match pricingServiceResponse.itemId == upc
    And match pricingServiceResponse.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == second_effective_date
    And match pricingServiceResponse.store.orderBy == orderByLowerCase
    And match pricingServiceResponse.store.sellBy == sellByLowerCase
    And match pricingServiceResponse.store.womenInfantChildFlg == "N"
    And match pricingServiceResponse.store.feeLinksCd == "0000"
    And match pricingServiceResponse.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse.store.tareWeightCd == "0"
    And match pricingServiceResponse.store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse.store.priceRequiredFlg == "N"
    And match pricingServiceResponse.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.store.upcType == "BASE"
    And match pricingServiceResponse.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse.store.referenceNFor == second_reference_nfor
    And match pricingServiceResponse.store.regular.unitPrice == second_price
    And match pricingServiceResponse.store.regular.nFor.count == second_nfor
    And match pricingServiceResponse.store.regular.nFor.price == second_price
    And match pricingServiceResponse.store.promo.unitPrice  == (second_promo_price/second_promo_nfor)
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse.store.promo.expirationDate, "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == second_promo_expiration
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse.store.promo.effectiveDate, "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == second_promo_effective
    And match pricingServiceResponse.store.promo.quantityLimit  == second_max_cpn
    And match pricingServiceResponse.store.promo.nFor.count  == second_promo_nfor
    And match pricingServiceResponse.store.promo.nFor.price  == second_promo_price
    And match pricingServiceResponse.store.promo.linkedOfferCode  == second_cpn_no
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag
    And match pricingServiceCall.response[1] == '#notpresent'
    And match pricingServiceResponse.store[1] == '#notpresent'

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info_payload] })

  @smoke @regression
  Scenario: Validate store future transaction date returns for future regular price
    * table events
      | event               | upc             | store   | regularPrice  | maxCpnQty     | cpnNo           | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | easCd         | twoTierEligibleFlag | effDate       | transactionDate | itemIds           | division |
      | 'DELETE_PRICE_INFO' | '0019235703715' | '00406' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent' | '#notpresent'   | '#notpresent'     | '014'    |
      | 'UPSERT_PRICE_INFO' | '0019235703715' | '00406' | 99.99         | null          | '0010000010375' | '5.0'             | null          | 'R018'        | 0             | null          | null          | 1             | '#notpresent' | 'Y'                 | "12/01/2025"  | '#notpresent'   | '#notpresent'     | '014'    |
      | 'PRICING_SERVICE'   | '0019235703715' | '00406' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent' | "2025-12-02"    | ['0019235703715'] | '014'    |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_payload = payloads_array[0]
    * def upsert_price_info_payload = payloads_array[1]
    * def pricing_svc_payload = payloads_array[2]

    #Read and mock the test payload
    * def upc = upsert_price_info_payload.upc
    * def new_price = upsert_price_info_payload.regularPrice
    * def regular_effective_date = upsert_price_info_payload.effDate
    * def transaction_date = pricing_svc_payload.transactionDate
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info_payload, upsert_price_info_payload] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]

    Then match pricingServiceResponse.itemId == upc
    And match pricingServiceResponse.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse.store.orderBy == orderByLowerCase
    And match pricingServiceResponse.store.sellBy == sellByLowerCase
    And match pricingServiceResponse.store.womenInfantChildFlg == "N"
    And match pricingServiceResponse.store.feeLinksCd == "0000"
    And match pricingServiceResponse.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse.store.tareWeightCd == "0"
    And match pricingServiceResponse.store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse.store.priceRequiredFlg == "N"
    And match pricingServiceResponse.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.store.upcType == "BASE"
    And match pricingServiceResponse.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse.store.referenceNFor == 1
    And match pricingServiceResponse.store.regular.unitPrice == new_price
    And match pricingServiceResponse.store.regular.nFor.count == 1
    And match pricingServiceResponse.store.regular.nFor.price == new_price
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info_payload] })

  @smoke @regression
  Scenario: Validate store future transaction date returns for future promo price
    * table events
      | event               | upc             | store   | regularPrice  | promoPrice    | promoNFor     | maxCpnQty     | cpnNo         | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | easCd         | promoEffectiveDate | promoExpirationDate | effDate       | transactionDate | itemIds           | division      |
      | 'DELETE_PRICE_INFO' | '0019235703716' | '00406' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '#notpresent'   | '#notpresent'     | '014'         |
      | 'UPSERT_PRICE_INFO' | '0019235703716' | '00406' | 3.99          | 7             | 1             | 25            | '987654479'   | '0.0'             | null          | 'R018'        | 0             | null          | null          | 1             | '#notpresent' | "01/22/2025"       | "02/22/2025"        | "01/01/2025"  | '#notpresent'   | '#notpresent'     | '014'         |
      | 'PRICING_SERVICE'   | '#notpresent'   | '00406' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '2025-01-22'    | ['0019235703716'] | '#notpresent' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_payload = payloads_array[0]
    * def upsert_price_info_payload = payloads_array[1]
    * def pricing_svc_payload = payloads_array[2]
    #Read and mock the test payload
    * def upc = upsert_price_info_payload.upc
    * def new_price = upsert_price_info_payload.regularPrice
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "yyyy-MM-dd")
    * def transaction_date = pricing_svc_payload.transactionDate
    * def promoPrice = upsert_price_info_payload.promoPrice
    * def promoNFor = upsert_price_info_payload.promoNFor
    * def maxCpn = upsert_price_info_payload.maxCpnQty
    * def cpnNo = upsert_price_info_payload.cpnNo
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info_payload, upsert_price_info_payload] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]

    #Validations of Pricing Service response
    Then match pricingServiceResponse.itemId == upc
    And match pricingServiceResponse.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse.store.orderBy == orderByLowerCase
    And match pricingServiceResponse.store.sellBy == sellByLowerCase
    And match pricingServiceResponse.store.womenInfantChildFlg == "N"
    And match pricingServiceResponse.store.feeLinksCd == "0000"
    And match pricingServiceResponse.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse.store.tareWeightCd == "0"
    And match pricingServiceResponse.store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse.store.priceRequiredFlg == "N"
    And match pricingServiceResponse.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.store.upcType == "BASE"
    And match pricingServiceResponse.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse.store.referenceNFor == 1
    And match pricingServiceResponse.store.regular.unitPrice == new_price
    And match pricingServiceResponse.store.regular.nFor.count == 1
    And match pricingServiceResponse.store.regular.nFor.price == new_price
    And match pricingServiceResponse.store.promo.unitPrice  == (promoPrice/promoNFor)
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse.store.promo.expirationDate, "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == promo_expiration_date
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse.store.promo.effectiveDate, "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse.store.promo.quantityLimit  == maxCpn
    And match pricingServiceResponse.store.promo.nFor.count  == promoNFor
    And match pricingServiceResponse.store.promo.nFor.price  == promoPrice
    And match pricingServiceResponse.store.promo.linkedOfferCode  == cpnNo
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info_payload] })

  @regression
  Scenario: Validate store pricing retrieved by base item
    * table events
      | event               | upc             | division | store   | regularPrice  | maxCpnQty     | cpnNo           | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | easCd         | effDate                           | transactionDate              | itemIds           | division |
      | 'DELETE_PRICE_INFO' | '0007934611741' | '014'    | '00383' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                | '#notpresent'     | '014'    |
      | 'UPSERT_PRICE_INFO' | '0007934611741' | '014'    | '00383' | 10.50         | null          | '0090000009876' | '0.0'             | null          | 'R018'        | 0             | null          | null          | 5             | '#notpresent' | parser.getDate("MM/dd/yyyy", -15) | '#notpresent'                | '#notpresent'     | '014'    |
      | 'PRICING_SERVICE'   | '#notpresent'   | '014'    | '00383' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | parser.getDate("yyyy-MM-dd") | ['0007934611741'] | '014'    |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_payload = payloads_array[0]
    * def upsert_price_info_payload = payloads_array[1]
    * def pricing_svc_payload = payloads_array[2]
    #Read and mock the test payload
    * def upc = upsert_price_info_payload.upc
    * def new_price = upsert_price_info_payload.regularPrice
    * def reg_expected_description = '$' + new_price.toString()
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "yyyy-MM-dd")
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info_payload, upsert_price_info_payload] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]

    Then match pricingServiceResponse.itemId == upc
    And match pricingServiceResponse.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse.store.orderBy == ''
    And match pricingServiceResponse.store.sellBy == ''
    And match pricingServiceResponse.store.electronicArticleSurveillanceCd == upsert_price_info_payload.easCd
    And match pricingServiceResponse.store.womenInfantChildFlg == "N"
    And match pricingServiceResponse.store.feeLinksCd == "0000"
    And match pricingServiceResponse.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse.store.tareWeightCd == "0"
    And match pricingServiceResponse.store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse.store.priceRequiredFlg == "N"
    And match pricingServiceResponse.store.fsaFlg == "N"
    And match pricingServiceResponse.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.store.upcType == "BASE"
    And match pricingServiceResponse.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse.store.referenceNFor == 5
    And match pricingServiceResponse.store.regular.unitPrice == new_price
    And match pricingServiceResponse.store.regular.equivalizedPriceUnit.unit == "PER EACH"
    And match pricingServiceResponse.store.regular.equivalizedPriceUnit.denomination == "CENT"
    And match pricingServiceResponse.store.regular.equivalizedPriceUnit.amount == 0.0
    And match pricingServiceResponse.store.regular.nFor.count == 1
    And match pricingServiceResponse.store.regular.nFor.price == new_price
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info_payload] })

  @regression
  Scenario: Validate store pricing retrieved by trailer item
    * table events
      | event                 | upc             | store         | regularPrice  | maxCpnQty     | cpnNo           | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | easCd         | twoTierEligibleFlag | effDate       | transactionDate | itemIds           | division      | base_item_id    | trailer_item_id |
      | 'DELETE_PRICE_INFO'   | '0007675016062' | '00406'       | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent' | '#notpresent'   | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent'   |
      | 'BASE_TRAILER_DELETE' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '0007675016062' | '0007675008144' |
      | 'BASE_TRAILER_INSERT' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '0007675016062' | '0007675008144' |
      | 'UPSERT_PRICE_INFO'   | '0007675016062' | '00383'       | 10.50         | null          | '0090000009876' | '1.0'             | null          | 'R018'        | 0             | null          | null          | 5             | '#notpresent' | 'Y'                 | '01/01/2025'  | '#notpresent'   | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent'   |
      | 'PRICING_SERVICE'     | '#notpresent'   | '00383'       | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent' | "2025-01-22"    | ['0007675008144'] | '014'         | '#notpresent'   | '#notpresent'   |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_payload = payloads_array[0]
    * def base_trailer_delete = payloads_array[1]
    * def base_trailer_insert = payloads_array[2]
    * def upsert_price_info_payload = payloads_array[3]
    * def pricing_svc_payload = payloads_array[4]

    * def upc = upsert_price_info_payload.upc
    * def trailer_item = "0007675008144"
    * def new_price = upsert_price_info_payload.regularPrice
    * def reg_expected_description = '$' + new_price.toString()
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "yyyy-MM-dd")
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info_payload, base_trailer_delete, base_trailer_insert, upsert_price_info_payload] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]

    Then match pricingServiceResponse.itemId == trailer_item
    And match pricingServiceResponse.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse.store.orderBy == 'unit'
    And match pricingServiceResponse.store.sellBy == 'unit'
    And match pricingServiceResponse.store.electronicArticleSurveillanceCd == upsert_price_info_payload.easCd
    And match pricingServiceResponse.store.womenInfantChildFlg == "N"
    And match pricingServiceResponse.store.feeLinksCd == "0000"
    And match pricingServiceResponse.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse.store.tareWeightCd == "0"
    And match pricingServiceResponse.store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse.store.priceRequiredFlg == "N"
    And match pricingServiceResponse.store.fsaFlg == "N"
    And match pricingServiceResponse.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.store.upcType == "TRAILER"
    And match pricingServiceResponse.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse.store.referenceNFor == 5
    And match pricingServiceResponse.store.regular.unitPrice == new_price
    And match pricingServiceResponse.store.regular.equivalizedPriceUnit.unit == "PER EACH"
    And match pricingServiceResponse.store.regular.equivalizedPriceUnit.denomination == "CENT"
    And match pricingServiceResponse.store.regular.equivalizedPriceUnit.amount == 0.0
    And match pricingServiceResponse.store.regular.nFor.count == 1
    And match pricingServiceResponse.store.regular.nFor.price == new_price
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp and base_trailer record
    * karate.call(test_data_generator_path, { events: [delete_price_info_payload, base_trailer_delete] })

  @regression
  Scenario: Validate store pricing of base and trailer gtins
    * table events
      | event                 | upc             | store         | regularPrice  | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | effDate       | transactionDate | itemIds                           | division      | base_item_id    | trailer_item_id |
      | 'DELETE_PRICE_INFO'   | '0007166200048' | '00383'       | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '014'         | '#notpresent'   | '#notpresent'   |
      | 'DELETE_PRICE_INFO'   | '0007042401333' | '00383'       | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '014'         | '#notpresent'   | '#notpresent'   |
      | 'BASE_TRAILER_DELETE' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent' | '0007166200048' | '0007166200641' |
      | 'BASE_TRAILER_INSERT' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent' | '0007166200048' | '0007166200641' |
      | 'BASE_TRAILER_DELETE' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent' | '0007042401333' | '0007042408103' |
      | 'BASE_TRAILER_INSERT' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                     | '#notpresent' | '0007042401333' | '0007042408103' |
      | 'UPSERT_PRICE_INFO'   | '0007166200048' | '00383'       | '6.50'        | '0.0'             | null          | 'R018'        | 0             | null          | null          | 5             | '01/01/2025'  | '#notpresent'   | '#notpresent'                     | '014'         | '#notpresent'   | '#notpresent'   |
      | 'UPSERT_PRICE_INFO'   | '0007042401333' | '00383'       | '9.99'        | '0.0'             | null          | 'R018'        | 0             | null          | null          | 1             | '01/01/2025'  | '#notpresent'   | '#notpresent'                     | '014'         | '#notpresent'   | '#notpresent'   |
      | 'PRICING_SERVICE'     | '#notpresent'   | null          | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | "2025-01-22"    | ['0007166200641','0007042408103'] | '014'         | '#notpresent'   | '#notpresent'   |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_payload = payloads_array[0]
    * def second_delete_price_info_payload = payloads_array[1]
    * def base_trailer_delete1 = payloads_array[2]
    * def base_trailer_insert1 = payloads_array[3]
    * def base_trailer_delete2 = payloads_array[4]
    * def base_trailer_insert2 = payloads_array[5]
    * def upsert_price_info_payload = payloads_array[6]
    * def second_upsert_price_info_payload = payloads_array[7]
    * def pricing_svc_payload = payloads_array[8]

    * def upc1 = upsert_price_info_payload.upc
    * def upc2 = second_upsert_price_info_payload.upc
    * def trailerItem1 = pricing_svc_payload.filter.itemIds[0]
    * def trailerItem2 = pricing_svc_payload.filter.itemIds[1]
    * def reg_expected_description1 = '$' + upsert_price_info_payload.regularPrice.toString()
    * def reg_expected_description2 = '$' + second_upsert_price_info_payload.regularPrice.toString()
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info_payload,second_delete_price_info_payload, base_trailer_delete1, base_trailer_delete2, base_trailer_insert1, base_trailer_insert2, upsert_price_info_payload, second_upsert_price_info_payload] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc1}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response
    * def pricingServiceResponse_trailer = pricingServiceResponse.filter(row => row.itemId == trailerItem2)[0]

    Then match pricingServiceResponse_trailer.itemId == trailerItem2
    And match pricingServiceResponse_trailer.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse_trailer.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse_trailer.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse_trailer.store.orderBy == orderByLowerCase
    And match pricingServiceResponse_trailer.store.sellBy == sellByLowerCase
    And match pricingServiceResponse_trailer.store.electronicArticleSurveillanceCd == second_upsert_price_info_payload.easCd
    And match pricingServiceResponse_trailer.store.womenInfantChildFlg == "N"
    And match pricingServiceResponse_trailer.store.feeLinksCd == "0000"
    And match pricingServiceResponse_trailer.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse_trailer.store.tareWeightCd == "0"
    And match pricingServiceResponse_trailer.store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse_trailer.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse_trailer.store.priceRequiredFlg == "N"
    And match pricingServiceResponse_trailer.store.fsaFlg == "N"
    And match pricingServiceResponse_trailer.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse_trailer.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse_trailer.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse_trailer.store.upcType == "TRAILER"
    And match pricingServiceResponse_trailer.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse_trailer.store.referenceNFor == 1
    And match pricingServiceResponse_trailer.store.regular.unitPrice == +second_upsert_price_info_payload.regularPrice
    And match pricingServiceResponse_trailer.store.regular.defaultDescription == reg_expected_description2
    And match pricingServiceResponse_trailer.store.regular.equivalizedPriceUnit.unit == "PER EACH"
    And match pricingServiceResponse_trailer.store.regular.equivalizedPriceUnit.denomination == "CENT"
    And match pricingServiceResponse_trailer.store.regular.equivalizedPriceUnit.amount == 0.0
    And match pricingServiceResponse_trailer.store.regular.nFor.count == 1
    And match pricingServiceResponse_trailer.store.regular.nFor.price == +second_upsert_price_info_payload.regularPrice
    And match pricingServiceResponse_trailer.store.labelCode == second_upsert_price_info_payload.labelCode
    And match pricingServiceResponse_trailer.store.twoTierEligibleFlag == second_upsert_price_info_payload.twoTierEligibleFlag

    * def pricingServiceResponse_trailer = pricingServiceResponse.filter(row => row.itemId == trailerItem1)[0]
    Then match pricingServiceResponse_trailer.itemId == trailerItem1
    And match pricingServiceResponse_trailer.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse_trailer.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse_trailer.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse_trailer.store.orderBy == orderByLowerCase
    And match pricingServiceResponse_trailer.store.sellBy == sellByLowerCase
    And match pricingServiceResponse_trailer.store.electronicArticleSurveillanceCd == upsert_price_info_payload.easCd
    And match pricingServiceResponse_trailer.store.womenInfantChildFlg == "N"
    And match pricingServiceResponse_trailer.store.feeLinksCd == "0000"
    And match pricingServiceResponse_trailer.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse_trailer.store.tareWeightCd == "0"
    And match pricingServiceResponse_trailer.store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse_trailer.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse_trailer.store.priceRequiredFlg == "N"
    And match pricingServiceResponse_trailer.store.fsaFlg == "N"
    And match pricingServiceResponse_trailer.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse_trailer.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse_trailer.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse_trailer.store.upcType == "TRAILER"
    And match pricingServiceResponse_trailer.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse_trailer.store.referenceNFor == 5
    And match pricingServiceResponse_trailer.store.regular.unitPrice == +upsert_price_info_payload.regularPrice
    And match pricingServiceResponse_trailer.store.regular.defaultDescription == reg_expected_description1
    And match pricingServiceResponse_trailer.store.regular.equivalizedPriceUnit.unit == "PER EACH"
    And match pricingServiceResponse_trailer.store.regular.equivalizedPriceUnit.denomination == "CENT"
    And match pricingServiceResponse_trailer.store.regular.equivalizedPriceUnit.amount == 0.0
    And match pricingServiceResponse_trailer.store.regular.nFor.count == 1
    And match pricingServiceResponse_trailer.store.regular.nFor.price == +upsert_price_info_payload.regularPrice
    And match pricingServiceResponse_trailer.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse_trailer.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info_payload, second_delete_price_info_payload, base_trailer_delete1, base_trailer_delete2] })

  @regression
  Scenario: Validate store pricing (regular/promo) and mixed upc types (base/trailer)
    * table events
      | event                 | upc             | division      | store         | regularPrice  | promoPrice    | promoNFor     | cpnNo           | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | easCd         | promoEffectiveDate                | promoExpirationDate              | effDate                           | transactionDate              | itemIds                           | division      | base_item_id    | trailer_item_id | item_id         | sell_by       |
      | 'DELETE_PRICE_INFO'   | '0400604804113' | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent'                     | '#notpresent'                | '#notpresent'                     | '014'         | '#notpresent'   | '#notpresent'   | '#notpresent'   | '#notpresent' |
      | 'DELETE_PRICE_INFO'   | '0019640920937' | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent'                     | '#notpresent'                | '#notpresent'                     | '014'         | '#notpresent'   | '#notpresent'   | '#notpresent'   | '#notpresent' |
      | 'DELETE_PRICE_INFO'   | '0000000096440' | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent'                     | '#notpresent'                | '#notpresent'                     | '014'         | '#notpresent'   | '#notpresent'   | '#notpresent'   | '#notpresent' |
      | 'BASE_TRAILER_DELETE' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent'                     | '#notpresent'                | '#notpresent'                     | '#notpresent' | '0019640920937' | '0000000096440' | '#notpresent'   | '#notpresent' |
      | 'DELETE_ITEM_ATTR'    | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent'                     | '#notpresent'                | '#notpresent'                     | '#notpresent' | '#notpresent'   | '#notpresent'   | '0400604804113' | '#notpresent' |
      | 'DELETE_ITEM_ATTR'    | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent'                     | '#notpresent'                | '#notpresent'                     | '#notpresent' | '#notpresent'   | '#notpresent'   | '0019640920937' | '#notpresent' |
      | 'UPSERT_ITEM_ATTR'    | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent'                     | '#notpresent'                | '#notpresent'                     | '#notpresent' | '#notpresent'   | '#notpresent'   | '0400604804113' | 'unit'        |
      | 'UPSERT_ITEM_ATTR'    | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent'                     | '#notpresent'                | '#notpresent'                     | '#notpresent' | '#notpresent'   | '#notpresent'   | '0019640920937' | 'unit'        |
      | 'BASE_TRAILER_INSERT' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent'                     | '#notpresent'                | '#notpresent'                     | '#notpresent' | '0019640920937' | '0000000096440' | '#notpresent'   | '#notpresent' |
      | 'UPSERT_PRICE_INFO'   | '0400604804113' | '014'         | '00383'       | '3.15'        | 6             | 2             | '0090000009876' | '1.0'             | null          | 'R014'        | 0             | null          | null          | 2             | '#notpresent' | parser.getDate("MM/dd/yyyy", -30) | parser.getDate("MM/dd/yyyy", 30) | parser.getDate("MM/dd/yyyy", -30) | '#notpresent'                | '#notpresent'                     | '014'         | '#notpresent'   | '#notpresent'   | '#notpresent'   | '#notpresent' |
      | 'UPSERT_PRICE_INFO'   | '0019640920937' | '014'         | '00383'       | '2.25'        | '#notpresent' | '#notpresent' | '#notpresent'   | '1.0'             | null          | 'R014'        | 0             | null          | null          | 2             | '#notpresent' | '#notpresent'                     | '#notpresent'                    | parser.getDate("MM/dd/yyyy", -30) | '#notpresent'                | '#notpresent'                     | '014'         | '#notpresent'   | '#notpresent'   | '#notpresent'   | '#notpresent' |
      | 'PRICING_SERVICE'     | '#notpresent'   | null          | null          | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                    | '#notpresent'                     | parser.getDate("yyyy-MM-dd") | ['0400604804113','0000000096440'] | '014'         | '#notpresent'   | '#notpresent'   | '#notpresent'   | '#notpresent' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def promo_delete_price_info_payload = payloads_array[0]
    * def regular_delete_price_info_payload = payloads_array[1]
    * def base_regular_delete_price_info_payload = payloads_array[2]
    * def base_trailer_delete = payloads_array[3]
    * def promo_delete_item_attr = payloads_array[4]
    * def regular_delete_item_attr = payloads_array[5]
    * def promo_upsert_item_attr = payloads_array[6]
    * def regular_upsert_item_attr = payloads_array[7]
    * def base_trailer_insert = payloads_array[8]
    * def promo_upsert_price_info_payload = payloads_array[9]
    * def regular_upsert_price_info_payload = payloads_array[10]
    * def pricing_svc_payload = payloads_array[11]

    * def upc_promo = promo_upsert_price_info_payload.upc
    * def upc_regular = regular_upsert_price_info_payload.upc
    * def trailerItem = pricing_svc_payload.filter.itemIds[1]
    * def reg_expected_description1 = '$' + promo_upsert_price_info_payload.regularPrice.toString()
    * def reg_expected_description2 = '$' + regular_upsert_price_info_payload.regularPrice.toString()
    * def division = promo_upsert_price_info_payload.division
    * def store = promo_upsert_price_info_payload.store
    * def effective_date = parser.parseDate(promo_upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(promo_upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_expiration_date = parser.parseDate(promo_upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [promo_delete_price_info_payload, regular_delete_price_info_payload, base_regular_delete_price_info_payload, base_trailer_delete, promo_delete_item_attr, regular_delete_item_attr, base_trailer_insert, promo_upsert_item_attr, regular_upsert_item_attr, promo_upsert_price_info_payload, regular_upsert_price_info_payload] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc_regular}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response
    * def pricingServiceResponse_trailer = pricingServiceResponse.filter(row => row.itemId == trailerItem)[0]

    Then match pricingServiceResponse_trailer.itemId == trailerItem
    And match pricingServiceResponse_trailer.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse_trailer.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse_trailer.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse_trailer.store.orderBy == ""
    And match pricingServiceResponse_trailer.store.sellBy == ""
    And match pricingServiceResponse_trailer.store.electronicArticleSurveillanceCd == regular_upsert_price_info_payload.easCd
    And match pricingServiceResponse_trailer.store.womenInfantChildFlg == "N"
    And match pricingServiceResponse_trailer.store.feeLinksCd == "0000"
    And match pricingServiceResponse_trailer.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse_trailer.store.tareWeightCd == "0"
    And match pricingServiceResponse_trailer.store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse_trailer.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse_trailer.store.priceRequiredFlg == "N"
    And match pricingServiceResponse_trailer.store.fsaFlg == "N"
    And match pricingServiceResponse_trailer.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse_trailer.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse_trailer.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse_trailer.store.upcType == "TRAILER"
    And match pricingServiceResponse_trailer.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse_trailer.store.regular.unitPrice == +regular_upsert_price_info_payload.regularPrice
    And match pricingServiceResponse_trailer.store.regular.equivalizedPriceUnit.unit == "PER EACH"
    And match pricingServiceResponse_trailer.store.regular.equivalizedPriceUnit.denomination == "CENT"
    And match pricingServiceResponse_trailer.store.regular.equivalizedPriceUnit.amount == 0.0
    And match pricingServiceResponse_trailer.store.regular.nFor.count == 1
    And match pricingServiceResponse_trailer.store.regular.nFor.price == +regular_upsert_price_info_payload.regularPrice
    And match pricingServiceResponse_trailer.store.labelCode == regular_upsert_price_info_payload.labelCode
    And match pricingServiceResponse_trailer.store.twoTierEligibleFlag == regular_upsert_price_info_payload.twoTierEligibleFlag

    * def pricingServiceResponse_trailer = pricingServiceResponse.filter(row => row.itemId == upc_promo)[0]
    Then match pricingServiceResponse_trailer.itemId == upc_promo
    And match pricingServiceResponse_trailer.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse_trailer.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse_trailer.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse_trailer.store.orderBy == orderByLowerCase
    And match pricingServiceResponse_trailer.store.sellBy == sellByLowerCase
    And match pricingServiceResponse_trailer.store.womenInfantChildFlg == "N"
    And match pricingServiceResponse_trailer.store.feeLinksCd == "0000"
    And match pricingServiceResponse_trailer.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse_trailer.store.tareWeightCd == "0"
    And match pricingServiceResponse_trailer.store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse_trailer.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse_trailer.store.priceRequiredFlg == "N"
    And match pricingServiceResponse_trailer.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse_trailer.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse_trailer.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse_trailer.store.upcType == "BASE"
    And match pricingServiceResponse_trailer.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse_trailer.store.referenceNFor == 2
    And match pricingServiceResponse_trailer.store.referencePrice == 1.0
    And match pricingServiceResponse_trailer.store.regular.unitPrice == +promo_upsert_price_info_payload.regularPrice
    And match pricingServiceResponse_trailer.store.regular.equivalizedPriceUnit.unit == "PER EACH"
    And match pricingServiceResponse_trailer.store.regular.equivalizedPriceUnit.denomination == "CENT"
    And match pricingServiceResponse_trailer.store.regular.equivalizedPriceUnit.amount == 0.0
    And match pricingServiceResponse_trailer.store.regular.nFor.count == 1
    And match pricingServiceResponse_trailer.store.regular.nFor.price == +promo_upsert_price_info_payload.regularPrice
    And match pricingServiceResponse_trailer.store.promo.unitPrice  == 3.0
    And match pricingServiceResponse_trailer.store.promo.defaultPromoDescription == "2/$6.00"
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse_trailer.store.promo.expirationDate, "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == promo_expiration_date
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse_trailer.store.promo.effectiveDate, "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse_trailer.store.promo.equivalizedPriceUnit.unit  == "PER EACH"
    And match pricingServiceResponse_trailer.store.promo.equivalizedPriceUnit.denomination  == "CENT"
    And match pricingServiceResponse_trailer.store.promo.equivalizedPriceUnit.amount  == 0.0
    And match pricingServiceResponse_trailer.store.promo.nFor.count  == 2
    And match pricingServiceResponse_trailer.store.promo.nFor.price  == 6.0
    And match pricingServiceResponse_trailer.store.promo.linkedOfferCode  == promo_upsert_price_info_payload.cpnNo
    And match pricingServiceResponse_trailer.store.labelCode == promo_upsert_price_info_payload.labelCode
    And match pricingServiceResponse_trailer.store.twoTierEligibleFlag == promo_upsert_price_info_payload.twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [promo_delete_price_info_payload, regular_delete_price_info_payload, base_regular_delete_price_info_payload, base_trailer_delete, promo_delete_item_attr] })

  @regression
  Scenario: Validate store pricing for item on retail when labelCode and twotier fields are empty
    * table events
      | event               | upc             | store   | regularPrice  | cpnNo           | referencePriceAmt | loyaltyFlag   | labelCode     | untPrcSizeCd  | untOvdCd      | referenceNFor | itemIds           | division |
      | 'DELETE_PRICE_INFO' | '2025052000000' | '00383' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '014'    |
      | 'UPSERT_PRICE_INFO' | '2025052000000' | '00383' | 2.95          | '0010000010375' | '0.0'             | null          | ''            | null          | null          | 1             | '#notpresent'     | '014'    |
      | 'PRICING_SERVICE'   | '#notpresent'   | '00383' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | ['2025052000000'] | '014'    |

    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_payload = payloads_array[0]
    * def upsert_price_info_payload = payloads_array[1]
    * def pricing_svc_payload = payloads_array[2]

    * def upc = upsert_price_info_payload.upc
    * def new_price = upsert_price_info_payload.regularPrice
    * def reg_expected_description = '$' + new_price.toString()
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info_payload, upsert_price_info_payload] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]

    Then match pricingServiceResponse.itemId == upc
    And match pricingServiceResponse.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse.store.orderBy == orderByLowerCase
    And match pricingServiceResponse.store.sellBy == sellByLowerCase
    And match pricingServiceResponse.store.womenInfantChildFlg == "N"
    And match pricingServiceResponse.store.feeLinksCd == "0000"
    And match pricingServiceResponse.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse.store.tareWeightCd == "0"
    And match pricingServiceResponse.store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse.store.priceRequiredFlg == "N"
    And match pricingServiceResponse.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.store.upcType == "BASE"
    And match pricingServiceResponse.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse.store.referenceNFor == 1
    And match pricingServiceResponse.store.regular.unitPrice == new_price
    And match pricingServiceResponse.store.regular.nFor.count == 1
    And match pricingServiceResponse.store.regular.nFor.price == new_price
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info_payload] })

  @regression
  Scenario: Validate store pricing for item on retail when labelCode and twotier fields are null
    * table events
      | event               | upc             | store   | regularPrice  | referencePriceAmt | loyaltyFlag   | labelCode     | untPrcSizeCd  | untOvdCd      | referenceNFor | twoTierEligibleFlag | itemIds           | division |
      | 'DELETE_PRICE_INFO' | '2025052000001' | '00383' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '014'    |
      | 'UPSERT_PRICE_INFO' | '2025052000001' | '00383' | 1.15          | '0.0'             | null          | null          | null          | null          | 1             | null                | '#notpresent'     | '014'    |
      | 'PRICING_SERVICE'   | '#notpresent'   | '00383' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | ['2025052000001'] | '014'    |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_payload = payloads_array[0]
    * def upsert_price_info_payload = payloads_array[1]
    * def pricing_svc_payload = payloads_array[2]

    * def upc = upsert_price_info_payload.upc
    * def new_price = upsert_price_info_payload.regularPrice
    * def reg_expected_description = '$' + new_price.toString()
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * upsert_price_info_payload.twoTierEligibleFlag = null
    * upsert_price_info_payload.labelCode = null

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info_payload, upsert_price_info_payload] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]

    Then match pricingServiceResponse.itemId == upc
    And match pricingServiceResponse.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse.store.orderBy == orderByLowerCase
    And match pricingServiceResponse.store.sellBy == sellByLowerCase
    And match pricingServiceResponse.store.womenInfantChildFlg == "N"
    And match pricingServiceResponse.store.feeLinksCd == "0000"
    And match pricingServiceResponse.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse.store.tareWeightCd == "0"
    And match pricingServiceResponse.store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse.store.priceRequiredFlg == "N"
    And match pricingServiceResponse.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.store.upcType == "BASE"
    And match pricingServiceResponse.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse.store.referenceNFor == 1
    And match pricingServiceResponse.store.regular.unitPrice == new_price
    And match pricingServiceResponse.store.regular.nFor.count == 1
    And match pricingServiceResponse.store.regular.nFor.price == new_price
    And match pricingServiceResponse.store.labelCode == '#notpresent'
    And match pricingServiceResponse.store.twoTierEligibleFlag == '#notpresent'

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info_payload] })

  @regression
  Scenario: Validate store pricing for an item on regular retail by facility id
    * table events
      | event               | upc             | store         | regularPrice  | cpnNo           | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | twoTierEligibleFlag | itemIds           | division      |
      | 'DELETE_PRICE_INFO' | '2025071500000' | '00383'       | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '014'         |
      | 'UPSERT_PRICE_INFO' | '2025071500000' | '00383'       | 12.99         | '0010000010375' | '10.0'            | null          | 'R014'        | null          | null          | null          | 5             | 'Y'                 | '#notpresent'     | '014'         |
      | 'PRICING_SERVICE'   | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | ['2025071500000'] | '#notpresent' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_payload = payloads_array[0]
    * def upsert_price_info_payload = payloads_array[1]
    * def pricing_svc_payload = payloads_array[2]

    * def upc = upsert_price_info_payload.upc
    * def new_price = upsert_price_info_payload.regularPrice
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * remove pricing_svc_payload.division
    * remove pricing_svc_payload.store
    * set pricing_svc_payload.facilityId = '14312'

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info_payload, upsert_price_info_payload] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]

    Then match pricingServiceResponse.itemId == upc
    And match pricingServiceResponse.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse.store.location.facilityId == pricing_svc_payload.facilityId
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse.store.orderBy == orderByLowerCase
    And match pricingServiceResponse.store.sellBy == sellByLowerCase
    And match pricingServiceResponse.store.womenInfantChildFlg == "N"
    And match pricingServiceResponse.store.feeLinksCd == "0000"
    And match pricingServiceResponse.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse.store.tareWeightCd == "0"
    And match pricingServiceResponse.store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse.store.priceRequiredFlg == "N"
    And match pricingServiceResponse.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.store.upcType == "BASE"
    And match pricingServiceResponse.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse.store.referenceNFor == 5
    And match pricingServiceResponse.store.regular.unitPrice == new_price
    And match pricingServiceResponse.store.regular.nFor.count == 1
    And match pricingServiceResponse.store.regular.nFor.price == new_price
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_price_info_payload] })

  @regression
  Scenario: Validate store pricing for an Unit/Unit item
    * table events
      | event               | upc             | store         | regularPrice  | cpnNo           | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | twoTierEligibleFlag | itemIds           | division      | item_id         | sell_by       |
      | 'DELETE_PRICE_INFO' | '2025071500001' | '00383'       | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' |
      | 'UPSERT_PRICE_INFO' | '2025071500001' | '00383'       | 5.50          | '0010000010375' | '0.0'             | null          | 'R014'        | 0             | null          | null          | 2             | 'N'                 | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' |
      | 'PRICING_SERVICE'   | '#notpresent'   | '00383'       | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | ['2025071500001'] | '#notpresent' | '#notpresent'   | '#notpresent' |
      | 'DELETE_ITEM_ATTR'  | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '#notpresent' | '2025071500001' | '#notpresent' |
      | 'UPSERT_ITEM_ATTR'  | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '#notpresent' | '2025071500001' | 'unit'        |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_payload = payloads_array[0]
    * def upsert_price_info_payload = payloads_array[1]
    * def pricing_svc_payload = payloads_array[2]
    * def delete_item_attr = payloads_array[3]
    * def upsert_item_attr = payloads_array[4]

    * def upc = upsert_price_info_payload.upc
    * def new_price = upsert_price_info_payload.regularPrice
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_item_attr, delete_price_info_payload, upsert_item_attr, upsert_price_info_payload] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]

    Then match pricingServiceResponse.itemId == upc
    And match pricingServiceResponse.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse.store.orderBy == orderByLowerCase
    And match pricingServiceResponse.store.sellBy == sellByLowerCase
    And match pricingServiceResponse.store.womenInfantChildFlg == upsert_price_info_payload.wicFl
    And match pricingServiceResponse.store.feeLinksCd == upsert_price_info_payload.depPluNo
    And match pricingServiceResponse.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse.store.tareWeightCd == upsert_price_info_payload.newTareCd
    And match pricingServiceResponse.store.restrictedSaleItemCd == upsert_price_info_payload.rstSlsCd
    And match pricingServiceResponse.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse.store.priceRequiredFlg == upsert_price_info_payload.prcReqFl
    And match pricingServiceResponse.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.store.upcType == "BASE"
    And match pricingServiceResponse.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse.store.referenceNFor == upsert_price_info_payload.referenceNFor
    And match pricingServiceResponse.store.regular.unitPrice == new_price
    And match pricingServiceResponse.store.regular.nFor.count == +upsert_price_info_payload.regularNFor
    And match pricingServiceResponse.store.regular.nFor.price == new_price
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_item_attr, delete_price_info_payload] })

  @regression
  Scenario: Validate store pricing for an Unit/Weight item
    * table events
      | event               | upc             | store         | regularPrice  | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | twoTierEligibleFlag | itemIds           | division      | item_id         | sell_by       |
      | 'DELETE_PRICE_INFO' | '2025071500002' | '00383'       | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' |
      | 'UPSERT_PRICE_INFO' | '2025071500002' | '00383'       | 29.50         | '0.0'             | 'L'           | 'R014'        | 0             | null          | null          | 1             | 'N'                 | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' |
      | 'PRICING_SERVICE'   | '#notpresent'   | '00383'       | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | ['2025071500002'] | '#notpresent' | '#notpresent'   | '#notpresent' |
      | 'DELETE_ITEM_ATTR'  | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '#notpresent' | '2025071500002' | '#notpresent' |
      | 'UPSERT_ITEM_ATTR'  | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '#notpresent' | '2025071500002' | 'weight'      |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_payload = payloads_array[0]
    * def upsert_price_info_payload = payloads_array[1]
    * def pricing_svc_payload = payloads_array[2]
    * def delete_item_attr = payloads_array[3]
    * def upsert_item_attr = payloads_array[4]

    * def upc = upsert_price_info_payload.upc
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_item_attr, delete_price_info_payload, upsert_item_attr, upsert_price_info_payload] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]

    Then match pricingServiceResponse.itemId == upc
    And match pricingServiceResponse.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse.store.orderBy == orderByLowerCase
    And match pricingServiceResponse.store.sellBy == sellByLowerCase
    And match pricingServiceResponse.store.womenInfantChildFlg == upsert_price_info_payload.wicFl
    And match pricingServiceResponse.store.feeLinksCd == upsert_price_info_payload.depPluNo
    And match pricingServiceResponse.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse.store.tareWeightCd == upsert_price_info_payload.newTareCd
    And match pricingServiceResponse.store.restrictedSaleItemCd == upsert_price_info_payload.rstSlsCd
    And match pricingServiceResponse.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse.store.priceRequiredFlg == upsert_price_info_payload.prcReqFl
    And match pricingServiceResponse.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.store.upcType == "BASE"
    And match pricingServiceResponse.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse.store.referenceNFor == upsert_price_info_payload.referenceNFor
    And match pricingServiceResponse.store.regular.unitPrice == +upsert_price_info_payload.regularPrice
    And match pricingServiceResponse.store.regular.nFor.count == +upsert_price_info_payload.regularNFor
    And match pricingServiceResponse.store.regular.nFor.price == +upsert_price_info_payload.regularPrice
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_item_attr, delete_price_info_payload] })

  @regression
  Scenario: Validate store pricing for an Weight/Weight item
    * table events
      | event               | upc             | store         | regularPrice  | referencePriceAmt | maxCpnQty     | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | twoTierEligibleFlag | itemIds           | division      | item_id         | sell_by       | order_by      |
      | 'DELETE_PRICE_INFO' | '2025071500003' | '00383'       | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' |
      | 'DELETE_ITEM_ATTR'  | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '#notpresent' | '2025071500003' | '#notpresent' | '#notpresent' |
      | 'UPSERT_ITEM_ATTR'  | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '#notpresent' | '2025071500003' | 'weight'      | 'weight'      |
      | 'UPSERT_PRICE_INFO' | '2025071500003' | '00383'       | 11.11         | '9.0'             | null          | null          | 'R014'        | 0             | null          | null          | 1             | 'Y'                 | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' |
      | 'PRICING_SERVICE'   | '#notpresent'   | '00383'       | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | ['2025071500003'] | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' |

    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def delete_item_attr = payloads_array[1]
    * def upsert_item_attr = payloads_array[2]
    * def upsert_price_info_payload = payloads_array[3]
    * def pricing_svc_payload = payloads_array[4]

    * def upc = upsert_price_info_payload.upc
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, delete_item_attr, upsert_item_attr, upsert_price_info_payload] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]

    Then match pricingServiceResponse.itemId == upc
    And match pricingServiceResponse.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse.store.orderBy == orderByLowerCase
    And match pricingServiceResponse.store.sellBy == sellByLowerCase
    And match pricingServiceResponse.store.womenInfantChildFlg == upsert_price_info_payload.wicFl
    And match pricingServiceResponse.store.feeLinksCd == upsert_price_info_payload.depPluNo
    And match pricingServiceResponse.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse.store.tareWeightCd == upsert_price_info_payload.newTareCd
    And match pricingServiceResponse.store.restrictedSaleItemCd == upsert_price_info_payload.rstSlsCd
    And match pricingServiceResponse.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse.store.priceRequiredFlg == upsert_price_info_payload.prcReqFl
    And match pricingServiceResponse.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.store.upcType == "BASE"
    And match pricingServiceResponse.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse.store.referenceNFor == upsert_price_info_payload.referenceNFor
    And match pricingServiceResponse.store.regular.unitPrice == +upsert_price_info_payload.regularPrice
    And match pricingServiceResponse.store.regular.nFor.count == +upsert_price_info_payload.regularNFor
    And match pricingServiceResponse.store.regular.nFor.price == +upsert_price_info_payload.regularPrice
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_item_attr, delete_price_info] })

  @regression
  Scenario: Validate store pricing for item linked to BOGO promo
    * table events
      | event               | upc             | store         | regularPrice  | promoPrice    | promoNFor     | maxCpnQty     | cpnNo           | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | promoEffectiveDate | promoExpirationDate | twoTierEligibleFlag | itemIds           | division      | item_id         | sell_by       | order_by      |
      | 'DELETE_PRICE_INFO' | '2025071500004' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' |
      | 'UPSERT_PRICE_INFO' | '2025071500004' | '00383'       | 15            | 15            | 2             | '99'          | '0010000027153' | '1.0'             | 'B'           | 'CLB0'        | 0             | null          | null          | 1             | "10/22/2024"       | "10/22/2027"        | 'N'                 | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' |
      | 'PRICING_SERVICE'   | '#notpresent'   | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent'       | ['2025071500004'] | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' |
      | 'DELETE_ITEM_ATTR'  | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent'       | '#notpresent'     | '#notpresent' | '2025071500004' | '#notpresent' | '#notpresent' |
      | 'UPSERT_ITEM_ATTR'  | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent'       | '#notpresent'     | '#notpresent' | '2025071500004' | 'unit'        | 'unit'        |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_payload = payloads_array[0]
    * def upsert_price_info_payload = payloads_array[1]
    * def pricing_svc_payload = payloads_array[2]
    * def delete_item_attr = payloads_array[3]
    * def upsert_item_attr = payloads_array[4]

    * def upc = upsert_price_info_payload.upc
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_item_attr, delete_price_info_payload, upsert_item_attr, upsert_price_info_payload] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]

    Then match pricingServiceResponse.itemId == upc
    And match pricingServiceResponse.store.displayTemplate == "BOGO"
    And match pricingServiceResponse.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse.store.orderBy == orderByLowerCase
    And match pricingServiceResponse.store.sellBy == sellByLowerCase
    And match pricingServiceResponse.store.womenInfantChildFlg == upsert_price_info_payload.wicFl
    And match pricingServiceResponse.store.feeLinksCd == upsert_price_info_payload.depPluNo
    And match pricingServiceResponse.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse.store.tareWeightCd == upsert_price_info_payload.newTareCd
    And match pricingServiceResponse.store.restrictedSaleItemCd == upsert_price_info_payload.rstSlsCd
    And match pricingServiceResponse.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse.store.priceRequiredFlg == upsert_price_info_payload.prcReqFl
    And match pricingServiceResponse.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.store.upcType == "BASE"
    And match pricingServiceResponse.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse.store.referenceNFor == upsert_price_info_payload.referenceNFor
    And match pricingServiceResponse.store.regular.unitPrice == +upsert_price_info_payload.regularPrice
    And match pricingServiceResponse.store.regular.defaultDescription == "$15.00"
    And match pricingServiceResponse.store.regular.equivalizedPriceUnit.unit  == "PER EACH"
    And match pricingServiceResponse.store.regular.equivalizedPriceUnit.denomination  == "CENT"
    And match pricingServiceResponse.store.regular.equivalizedPriceUnit.amount  == 0.0
    And match pricingServiceResponse.store.regular.nFor.count == +upsert_price_info_payload.regularNFor
    And match pricingServiceResponse.store.regular.nFor.price == +upsert_price_info_payload.regularPrice
    And match pricingServiceResponse.store.promo.unitPrice  == (+upsert_price_info_payload.promoPrice/+upsert_price_info_payload.promoNFor)
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse.store.promo.expirationDate, "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == expiration_date
    And match pricingServiceResponse.store.promo.defaultDescription == "2 for $15.00"
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse.store.promo.effectiveDate, "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse.store.promo.defaultPromoDescription == "Buy 2 Get 1 Free"
    And match pricingServiceResponse.store.promo.quantityLimit  == +upsert_price_info_payload.maxCpnQty
    And match pricingServiceResponse.store.promo.equivalizedPriceUnit.unit  == "PER EACH"
    And match pricingServiceResponse.store.promo.equivalizedPriceUnit.denomination  == "CENT"
    And match pricingServiceResponse.store.promo.equivalizedPriceUnit.amount  == 0.0
    And match pricingServiceResponse.store.promo.nFor.count  == +upsert_price_info_payload.promoNFor
    And match pricingServiceResponse.store.promo.nFor.price  == +upsert_price_info_payload.promoPrice
    And match pricingServiceResponse.store.promo.linkedOfferCode  == upsert_price_info_payload.cpnNo
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_item_attr, delete_price_info_payload] })

  @regression
  Scenario: Validate store pricing for item linked to MustBuy promo
    * table events
      | event               | upc             | store         | regularPrice  | promoPrice    | promoNFor     | maxCpnQty     | cpnNo           | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | promoEffectiveDate | promoExpirationDate | twoTierEligibleFlag | itemIds           | division      | item_id         | sell_by       | order_by      |
      | 'DELETE_PRICE_INFO' | '2025071500005' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent'       | '#notpresent'     | '014'         | '#notpresent'   | '#notpresent' | '#notpresent' |
      | 'UPSERT_PRICE_INFO' | '2025071500005' | '00383'       | 17            | 45            | 2             | '99'          | '0010000027154' | '1.0'             | 'L'           | 'WQTY'        | 0             | null          | null          | 1             | "10/22/2024"       | "10/22/2027"        | 'N'                 | '#notpresent'     | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' |
      | 'PRICING_SERVICE'   | '#notpresent'   | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent'       | ['2025071500005'] | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' |
      | 'DELETE_ITEM_ATTR'  | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent'       | '#notpresent'     | '#notpresent' | '2025071500005' | '#notpresent' | '#notpresent' |
      | 'UPSERT_ITEM_ATTR'  | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent'       | '#notpresent'     | '#notpresent' | '2025071500005' | 'unit'        | 'unit'        |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_payload = payloads_array[0]
    * def upsert_price_info_payload = payloads_array[1]
    * def pricing_svc_payload = payloads_array[2]
    * def delete_item_attr = payloads_array[3]
    * def upsert_item_attr = payloads_array[4]

    * def upc = upsert_price_info_payload.upc
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_item_attr, delete_price_info_payload, upsert_item_attr, upsert_price_info_payload] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]

    Then match pricingServiceResponse.itemId == upc
    And match pricingServiceResponse.store.displayTemplate == "MustBuy"
    And match pricingServiceResponse.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse.store.orderBy == orderByLowerCase
    And match pricingServiceResponse.store.sellBy == sellByLowerCase
    And match pricingServiceResponse.store.womenInfantChildFlg == upsert_price_info_payload.wicFl
    And match pricingServiceResponse.store.feeLinksCd == upsert_price_info_payload.depPluNo
    And match pricingServiceResponse.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse.store.tareWeightCd == upsert_price_info_payload.newTareCd
    And match pricingServiceResponse.store.restrictedSaleItemCd == upsert_price_info_payload.rstSlsCd
    And match pricingServiceResponse.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse.store.priceRequiredFlg == upsert_price_info_payload.prcReqFl
    And match pricingServiceResponse.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.store.upcType == "BASE"
    And match pricingServiceResponse.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricingServiceResponse.store.referenceNFor == upsert_price_info_payload.referenceNFor
    And match pricingServiceResponse.store.regular.unitPrice == +upsert_price_info_payload.regularPrice
    And match pricingServiceResponse.store.regular.defaultDescription == "Buy 1 for $17.00"
    And match pricingServiceResponse.store.regular.equivalizedPriceUnit.unit  == "PER EACH"
    And match pricingServiceResponse.store.regular.equivalizedPriceUnit.denomination  == "CENT"
    And match pricingServiceResponse.store.regular.equivalizedPriceUnit.amount  == 0.0
    And match pricingServiceResponse.store.regular.nFor.count == +upsert_price_info_payload.regularNFor
    And match pricingServiceResponse.store.regular.nFor.price == +upsert_price_info_payload.regularPrice
    And match pricingServiceResponse.store.promo.unitPrice  == +upsert_price_info_payload.regularPrice
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse.store.promo.expirationDate, "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == expiration_date
    And match pricingServiceResponse.store.promo.defaultDescription == "Buy 2 for $45.00"
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse.store.promo.effectiveDate, "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse.store.promo.defaultPromoDescription == "Buy 2 for $45.00 when you buy 2 or more in the same transaction. With card."
    And match pricingServiceResponse.store.promo.quantityLimit  == +upsert_price_info_payload.maxCpnQty
    And match pricingServiceResponse.store.promo.equivalizedPriceUnit.unit  == "PER EACH"
    And match pricingServiceResponse.store.promo.equivalizedPriceUnit.denomination  == "CENT"
    And match pricingServiceResponse.store.promo.equivalizedPriceUnit.amount  == 0.0
    And match pricingServiceResponse.store.promo.nFor.count  == +upsert_price_info_payload.promoNFor
    And match pricingServiceResponse.store.promo.nFor.price  == +upsert_price_info_payload.promoPrice
    And match pricingServiceResponse.store.promo.linkedOfferCode  == upsert_price_info_payload.cpnNo
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_item_attr, delete_price_info_payload] })

  @regression
  Scenario: Validate store pricing for item linked to NET VALUE promo
    * table events
      | event                         | upc             | division      | store         | regularPrice  | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | itemIds           | linkedOffer     | transactionDate              | item_id         | sell_by       | order_by      | cpurCoupon      | cpurExpDate                      | cpurKma       | cpurDiv       | itemId          | timestamp                                           |
      | 'DELETE_PRICE_INFO'           | '2025071500010' | '014'         | '00383'       | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'   | '#notpresent'                | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                                       |
      | 'DELETE_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'   | '#notpresent'                | '2025071500010' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                                       |
      | 'UPSERT_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'   | '#notpresent'                | '2025071500010' | 'unit'        | 'unit'        | '#notpresent'   | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                                       |
      | 'LINKED_OFFER_DELETE_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'   | '#notpresent'                | '#notpresent'   | '#notpresent' | '#notpresent' | '0010000099990' | '#notpresent'                    | '014'         | '014'         | '#notpresent'   | '#notpresent'                                       |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'   | '#notpresent'                | '#notpresent'   | '#notpresent' | '#notpresent' | '0010000099990' | parser.getDate("yyyy-MM-dd", 30) | '014'         | '014'         | '#notpresent'   | '#notpresent'                                       |
      | 'INSERT_LINKED_OFFER'         | '#notpresent'   | '014'         | '00383'       | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '0010000099990' | '#notpresent'                | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent' | '#notpresent' | '2025071500010' | parser.getDate("yyyy-MM-dd", -1) + "T19:51:50.311Z" |
      | 'UPSERT_PRICE_INFO'           | '2025071500010' | '014'         | '00383'       | 12            | '1.0'             | null          | 'R014'        | 0             | null          | null          | 1             | '#notpresent'     | '#notpresent'   | '#notpresent'                | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                                       |
      | 'PRICING_SERVICE'             | '#notpresent'   | '014'         | '00383'       | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | ['2025071500010'] | '#notpresent'   | parser.getDate("yyyy-MM-dd") | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                                       |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_payload = payloads_array[0]
    * def delete_item_attr = payloads_array[1]
    * def upsert_item_attr = payloads_array[2]
    * def delete_linked_offer = payloads_array[3]
    * def upsert_linked_offer = payloads_array[4]
    * def insert_epc_linked_offer = payloads_array[5]
    * def upsert_price_info_payload = payloads_array[6]
    * def pricing_svc_payload = payloads_array[7]

    * def upc = upsert_price_info_payload.upc
    * def linked_offer_cd = upsert_linked_offer.cpurCoupon
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(insert_epc_linked_offer.emergencyPriceChanges[0].timestamp, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd", "UTC")
    * def promo_expiration_date = upsert_linked_offer.cpurExpDate

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_item_attr, delete_price_info_payload, delete_linked_offer, upsert_item_attr, upsert_price_info_payload, upsert_linked_offer, insert_epc_linked_offer] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]

    Then match pricingServiceResponse.itemId == upc
    And match pricingServiceResponse.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse.store.orderBy == orderByLowerCase
    And match pricingServiceResponse.store.sellBy == sellByLowerCase
    And match pricingServiceResponse.store.womenInfantChildFlg == upsert_price_info_payload.wicFl
    And match pricingServiceResponse.store.feeLinksCd == upsert_price_info_payload.depPluNo
    And match pricingServiceResponse.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse.store.tareWeightCd == upsert_price_info_payload.newTareCd
    And match pricingServiceResponse.store.restrictedSaleItemCd == upsert_price_info_payload.rstSlsCd
    And match pricingServiceResponse.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse.store.priceRequiredFlg == upsert_price_info_payload.prcReqFl
    And match pricingServiceResponse.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.store.source == "ngpp-ppcrealtimeprice"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.store.upcType == "BASE"
    And match pricingServiceResponse.store.eventType == "INSERT_LINKED_OFFER"
    And match pricingServiceResponse.store.referenceNFor == upsert_price_info_payload.referenceNFor
    And match pricingServiceResponse.store.regular.unitPrice ==  upsert_price_info_payload.regularPrice
    And match pricingServiceResponse.store.regular.nFor.count == +upsert_price_info_payload.regularNFor
    And match pricingServiceResponse.store.regular.nFor.price ==  upsert_price_info_payload.regularPrice
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag
    And match pricingServiceResponse.store.promo.unitPrice ==  +upsert_linked_offer.cpurRedPrice1
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse.store.promo.expirationDate, "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == upsert_linked_offer.cpurExpDate
    And match pricingServiceResponse.store.promo.defaultDescription == "$1.99"
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse.store.promo.effectiveDate, "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse.store.promo.defaultPromoDescription == "$1.99"
    And match pricingServiceResponse.store.promo.equivalizedPriceUnit.unit  == "PER EACH"
    And match pricingServiceResponse.store.promo.equivalizedPriceUnit.denomination  == "CENT"
    And match pricingServiceResponse.store.promo.equivalizedPriceUnit.amount  == 0.0
    And match pricingServiceResponse.store.promo.nFor.count  == +upsert_linked_offer.cpurRedQty
    And match pricingServiceResponse.store.promo.nFor.price  == +upsert_linked_offer.cpurRedPrice1
    And match pricingServiceResponse.store.promo.linkedOfferCode  == upsert_linked_offer.cpurCoupon
    And match pricingServiceResponse.store.offerCode == upsert_linked_offer.cpurCoupon
    And match pricingServiceResponse.store.electronicArticleSurveillanceCd == upsert_price_info_payload.easCd
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    And karate.call(test_data_generator_path, { events: [delete_item_attr, delete_price_info_payload, delete_linked_offer] })

  @regression
  Scenario: Validate sotre pricing for item with CENTS_OFF promo
    * table events
      | event                         | upc             | division      | store         | regularPrice  | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | twoTierEligibleFlag | itemIds           | transactionDate              | item_id         | sell_by       | order_by      | cpurCoupon      | cpurExpDate                      | cpurCouponType | cpurCentsOff  | cpurKma       | cpurDiv       | itemId          | linkedOffer     | timestamp                                           |
      | 'DELETE_PRICE_INFO'           | '2025071500011' | '014'         | '00383'       | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '#notpresent'                | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'   | '#notpresent'                                       |
      | 'DELETE_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '2025071500011'   | '#notpresent'                | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'   | '#notpresent'                                       |
      | 'LINKED_OFFER_DELETE_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '#notpresent'                | '#notpresent'   | '#notpresent' | '#notpresent' | '0010000099991' | '#notpresent'                    | '#notpresent'  | '#notpresent' | '014'         | '014'         | '#notpresent'   | '#notpresent'   | '#notpresent'                                       |
      | 'UPSERT_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '#notpresent'                | '2025071500011' | 'unit'        | 'unit'        | '#notpresent'   | '#notpresent'                    | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'   | '#notpresent'                                       |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '#notpresent'                | '#notpresent'   | '#notpresent' | '#notpresent' | '0010000099991' | parser.getDate("yyyy-MM-dd", 30) | 'C'            | '0.50'        | '014'         | '014'         | '#notpresent'   | '#notpresent'   | '#notpresent'                                       |
      | 'INSERT_LINKED_OFFER'         | '#notpresent'   | '014'         | '00383'       | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '#notpresent'                | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' | '2025071500011' | '0010000099991' | parser.getDate("yyyy-MM-dd", -1) + "T19:51:50.311Z" |
      | 'UPSERT_PRICE_INFO'           | '2025071500011' | '014'         | '00383'       | 10            | '1.0'             | null          | 'R014'        | 0             | null          | null          | 1             | 'N'                 | '#notpresent'     | '#notpresent'                | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'   | '#notpresent'                                       |
      | 'PRICING_SERVICE'             | '#notpresent'   | '014'         | '00383'       | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | ['2025071500011'] | parser.getDate("yyyy-MM-dd") | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'   | '#notpresent'                                       |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_payload = payloads_array[0]
    * def delete_item_attr = payloads_array[1]
    * def upsert_item_attr = payloads_array[3]
    * def delete_linked_offer = payloads_array[2]
    * def upsert_linked_offer = payloads_array[4]
    * def insert_epc_linked_offer = payloads_array[5]
    * def upsert_price_info_payload = payloads_array[6]
    * def pricing_svc_payload = payloads_array[7]

    * def upc = upsert_price_info_payload.upc
    * def linked_offer_cd = upsert_linked_offer.cpurCoupon
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(insert_epc_linked_offer.emergencyPriceChanges[0].timestamp, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd", "UTC")
    * def promo_expiration_date = upsert_linked_offer.cpurExpDate

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_item_attr, delete_price_info_payload, delete_linked_offer, upsert_item_attr, upsert_price_info_payload, upsert_linked_offer, insert_epc_linked_offer] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]

    Then match pricingServiceResponse.itemId == upc
    And match pricingServiceResponse.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse.store.orderBy == orderByLowerCase
    And match pricingServiceResponse.store.sellBy == sellByLowerCase
    And match pricingServiceResponse.store.womenInfantChildFlg == upsert_price_info_payload.wicFl
    And match pricingServiceResponse.store.feeLinksCd == upsert_price_info_payload.depPluNo
    And match pricingServiceResponse.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse.store.tareWeightCd == upsert_price_info_payload.newTareCd
    And match pricingServiceResponse.store.restrictedSaleItemCd == upsert_price_info_payload.rstSlsCd
    And match pricingServiceResponse.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse.store.priceRequiredFlg == upsert_price_info_payload.prcReqFl
    And match pricingServiceResponse.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.store.source == "ngpp-ppcrealtimeprice"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.store.upcType == "BASE"
    And match pricingServiceResponse.store.eventType == "INSERT_LINKED_OFFER"
    And match pricingServiceResponse.store.referenceNFor == upsert_price_info_payload.referenceNFor
    And match pricingServiceResponse.store.regular.unitPrice ==  upsert_price_info_payload.regularPrice
    And match pricingServiceResponse.store.regular.nFor.count == +upsert_price_info_payload.regularNFor
    And match pricingServiceResponse.store.regular.nFor.price ==  upsert_price_info_payload.regularPrice
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag
    And match pricingServiceResponse.store.promo.unitPrice ==  (+upsert_price_info_payload.regularPrice - +upsert_linked_offer.cpurCentsOff)
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse.store.promo.expirationDate, "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == upsert_linked_offer.cpurExpDate
    And match pricingServiceResponse.store.promo.defaultDescription == "$9.50"
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse.store.promo.effectiveDate, "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse.store.promo.defaultPromoDescription == "$9.50"
    And match pricingServiceResponse.store.promo.equivalizedPriceUnit.unit  == "PER EACH"
    And match pricingServiceResponse.store.promo.equivalizedPriceUnit.denomination  == "CENT"
    And match pricingServiceResponse.store.promo.equivalizedPriceUnit.amount  == 0.0
    And match pricingServiceResponse.store.promo.nFor.count  == +upsert_linked_offer.cpurRedQty
    And match pricingServiceResponse.store.promo.nFor.price  == (+upsert_price_info_payload.regularPrice - +upsert_linked_offer.cpurCentsOff)
    And match pricingServiceResponse.store.promo.linkedOfferCode  == upsert_linked_offer.cpurCoupon
    And match pricingServiceResponse.store.offerCode == upsert_linked_offer.cpurCoupon
    And match pricingServiceResponse.store.electronicArticleSurveillanceCd == upsert_price_info_payload.easCd
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    And karate.call(test_data_generator_path, { events: [delete_item_attr, delete_price_info_payload, delete_linked_offer] })

  @regression
  Scenario: Validate store pricing for item with PERCENT_OFF promo
    * table events
      | event                         | upc             | division      | store         | regularPrice  | promoPrice    | promoNFor     | maxCpnQty     | cpnNo         | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | referenceNFor | promoEffectiveDate | promoExpirationDate | twoTierEligibleFlag | itemIds           | linkedOffer     | effDate       | transactionDate              | sell_by       | order_by      | cpurCoupon      | cpurExpDate                      | cpurCouponType | cpurPcntItems | cpurKma       | cpurDiv       | itemId          | timestamp                                           |
      | 'DELETE_PRICE_INFO'           | '2025071500012' | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent'       | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent'                | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                                       |
      | 'DELETE_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent'       | '2025071500012'   | '#notpresent'   | '#notpresent' | '#notpresent'                | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                                       |
      | 'LINKED_OFFER_DELETE_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent'       | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent'                | '#notpresent' | '#notpresent' | '0010000099992' | '#notpresent'                    | '#notpresent'  | '#notpresent' | '014'         | '014'         | '#notpresent'   | '#notpresent'                                       |
      | 'UPSERT_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent'       | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent'                | 'unit'        | 'unit'        | '#notpresent'   | '#notpresent'                    | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                                       |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent'       | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent'                | '#notpresent' | '#notpresent' | '0010000099992' | parser.getDate("yyyy-MM-dd", 30) | 'P'            | '0.50'        | '014'         | '014'         | '#notpresent'   | '#notpresent'                                       |
      | 'INSERT_LINKED_OFFER'         | '#notpresent'   | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent'       | '#notpresent'     | '0010000099992' | '#notpresent' | '#notpresent'                | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' | '2025071500012' | parser.getDate("yyyy-MM-dd", -1) + "T19:51:50.311Z" |
      | 'UPSERT_PRICE_INFO'           | '2025071500012' | '#notpresent' | '00383'       | 25            | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '1.0'             | null          | 'R014'        | 0             | 1             | '#notpresent'      | '#notpresent'       | 'N'                 | '#notpresent'     | '#notpresent'   | '#notpresent' | '#notpresent'                | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                                       |
      | 'PRICING_SERVICE'             | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent'       | ['2025071500012'] | '#notpresent'   | '#notpresent' | parser.getDate("yyyy-MM-dd") | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                    | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                                       |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_payload = payloads_array[0]
    * def delete_item_attr = payloads_array[1]
    * def upsert_item_attr = payloads_array[3]
    * def delete_linked_offer = payloads_array[2]
    * def upsert_linked_offer = payloads_array[4]
    * def insert_epc_linked_offer = payloads_array[5]
    * def upsert_price_info_payload = payloads_array[6]
    * def pricing_svc_payload = payloads_array[7]

    * def upc = upsert_price_info_payload.upc
    * def linked_offer_cd = upsert_linked_offer.cpurCoupon
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(insert_epc_linked_offer.emergencyPriceChanges[0].timestamp, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd", "UTC")
    * def promo_expiration_date = upsert_linked_offer.cpurExpDate

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_item_attr, delete_price_info_payload, delete_linked_offer, upsert_item_attr, upsert_price_info_payload, upsert_linked_offer, insert_epc_linked_offer] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]

    Then match pricingServiceResponse.itemId == upc
    And match pricingServiceResponse.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse.store.orderBy == orderByLowerCase
    And match pricingServiceResponse.store.sellBy == sellByLowerCase
    And match pricingServiceResponse.store.womenInfantChildFlg == upsert_price_info_payload.wicFl
    And match pricingServiceResponse.store.feeLinksCd == upsert_price_info_payload.depPluNo
    And match pricingServiceResponse.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse.store.tareWeightCd == upsert_price_info_payload.newTareCd
    And match pricingServiceResponse.store.restrictedSaleItemCd == upsert_price_info_payload.rstSlsCd
    And match pricingServiceResponse.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse.store.priceRequiredFlg == upsert_price_info_payload.prcReqFl
    And match pricingServiceResponse.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.store.source == "ngpp-ppcrealtimeprice"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.store.upcType == "BASE"
    And match pricingServiceResponse.store.eventType == "INSERT_LINKED_OFFER"
    And match pricingServiceResponse.store.referenceNFor == upsert_price_info_payload.referenceNFor
    And match pricingServiceResponse.store.regular.unitPrice ==  upsert_price_info_payload.regularPrice
    And match pricingServiceResponse.store.regular.nFor.count == +upsert_price_info_payload.regularNFor
    And match pricingServiceResponse.store.regular.nFor.price ==  upsert_price_info_payload.regularPrice
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag
    And match pricingServiceResponse.store.promo.unitPrice ==  (+upsert_price_info_payload.regularPrice * +upsert_linked_offer.cpurPcntItems)
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse.store.promo.expirationDate, "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == upsert_linked_offer.cpurExpDate
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse.store.promo.effectiveDate, "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse.store.promo.defaultPromoDescription == "$12.50"
    And match pricingServiceResponse.store.promo.equivalizedPriceUnit.unit  == "PER EACH"
    And match pricingServiceResponse.store.promo.equivalizedPriceUnit.denomination  == "CENT"
    And match pricingServiceResponse.store.promo.equivalizedPriceUnit.amount  == 0.0
    And match pricingServiceResponse.store.promo.nFor.count  == +upsert_linked_offer.cpurRedQty
    And match pricingServiceResponse.store.promo.nFor.price  == (+upsert_price_info_payload.regularPrice * +upsert_linked_offer.cpurPcntItems)
    And match pricingServiceResponse.store.promo.linkedOfferCode  == upsert_linked_offer.cpurCoupon
    And match pricingServiceResponse.store.offerCode == upsert_linked_offer.cpurCoupon
    And match pricingServiceResponse.store.electronicArticleSurveillanceCd == upsert_price_info_payload.easCd
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    And karate.call(test_data_generator_path, { events: [delete_item_attr, delete_price_info_payload, delete_linked_offer] })

  @regression
  Scenario: Validate store pricing for item with an EPC INSERT_REGULAR
    * table events
      | event               | upc             | division      | store         | regularPrice  | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | referenceNFor | twoTierEligibleFlag | itemIds           | transactionDate              | sell_by       | order_by      | itemId          | timestamp                                           |
      | 'DELETE_PRICE_INFO' | '2025071500013' | '014'         | '00383'       | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '#notpresent'                | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                                       |
      | 'DELETE_ITEM_ATTR'  | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '2025071500013'   | '#notpresent'                | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                                       |
      | 'UPSERT_ITEM_ATTR'  | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '#notpresent'                | 'unit'        | 'unit'        | '#notpresent'   | '#notpresent'                                       |
      | 'UPSERT_PRICE_INFO' | '2025071500013' | '#notpresent' | '00383'       | 13            | '1.0'             | null          | 'R014'        | 0             | 1             | 'N'                 | '#notpresent'     | '#notpresent'                | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                                       |
      | 'INSERT_REGULAR'    | '#notpresent'   | '014'         | '00383'       | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '#notpresent'                | '#notpresent' | '#notpresent' | '2025071500013' | parser.getDate("yyyy-MM-dd", -1) + "T19:51:50.311Z" |
      | 'PRICING_SERVICE'   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | ['2025071500013'] | parser.getDate("yyyy-MM-dd") | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                                       |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_payload = payloads_array[0]
    * def delete_item_attr = payloads_array[1]
    * def upsert_item_attr = payloads_array[2]
    * def upsert_price_info_payload = payloads_array[3]
    * def epc_insert_regular = payloads_array[4]
    * def pricing_svc_payload = payloads_array[5]

    * def upc = upsert_price_info_payload.upc
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_item_attr, delete_price_info_payload, upsert_item_attr, upsert_price_info_payload, epc_insert_regular] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]

    Then match pricingServiceResponse.itemId == upc
    And match pricingServiceResponse.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse.store.orderBy == orderByLowerCase
    And match pricingServiceResponse.store.sellBy == sellByLowerCase
    And match pricingServiceResponse.store.womenInfantChildFlg == upsert_price_info_payload.wicFl
    And match pricingServiceResponse.store.feeLinksCd == upsert_price_info_payload.depPluNo
    And match pricingServiceResponse.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse.store.tareWeightCd == upsert_price_info_payload.newTareCd
    And match pricingServiceResponse.store.restrictedSaleItemCd == upsert_price_info_payload.rstSlsCd
    And match pricingServiceResponse.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse.store.priceRequiredFlg == upsert_price_info_payload.prcReqFl
    And match pricingServiceResponse.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.store.source == "ngpp-ppcrealtimeprice"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.store.upcType == "BASE"
    And match pricingServiceResponse.store.eventType == "INSERT_REGULAR"
    And match pricingServiceResponse.store.referenceNFor == upsert_price_info_payload.referenceNFor
    And match pricingServiceResponse.store.regular.unitPrice ==  epc_insert_regular.emergencyPriceChanges[0].regularPrice
    And match pricingServiceResponse.store.regular.nFor.count == +upsert_price_info_payload.regularNFor
    And match pricingServiceResponse.store.regular.nFor.price ==  epc_insert_regular.emergencyPriceChanges[0].regularPrice
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag
    And match pricingServiceResponse.store.electronicArticleSurveillanceCd == upsert_price_info_payload.easCd
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call(test_data_generator_path, { events: [delete_item_attr, delete_price_info_payload] })

  @regression
  Scenario: Validate store pricing for item with an EPC INSERT_PROMO
    * table events
      | event                         | upc             | division      | store         | regularPrice  | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | referenceNFor | twoTierEligibleFlag | itemIds           | transactionDate              | sell_by       | order_by      | itemId          | timestamp                                           | linkedOffer   | promoExpirationDate              |
      | 'DELETE_PRICE_INFO'           | '2025071500014' | '014'         | '00383'       | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '#notpresent'                | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                                       | '#notpresent' | '#notpresent'                    |
      | 'DELETE_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '2025071500014'   | '#notpresent'                | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                                       | '#notpresent' | '#notpresent'                    |
      | 'UPSERT_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '#notpresent'                | 'unit'        | 'unit'        | '#notpresent'   | '#notpresent'                                       | '#notpresent' | '#notpresent'                    |
      | 'UPSERT_PRICE_INFO'           | '2025071500014' | '#notpresent' | '00383'       | 6             | '1.0'             | null          | 'R014'        | 0             | 1             | 'N'                 | '#notpresent'     | '#notpresent'                | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                                       | '#notpresent' | '#notpresent'                    |
      | 'INSERT_PROMO'                | '#notpresent'   | '014'         | '00383'       | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '#notpresent'                | '#notpresent' | '#notpresent' | '2025071500014' | parser.getDate("yyyy-MM-dd", -1) + "T19:51:50.311Z" | '99104'       | parser.getDate("yyyy-MM-dd", 30) |
      | 'PRICING_SERVICE'             | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | ['2025071500014'] | parser.getDate("yyyy-MM-dd") | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'                                       | '#notpresent' | '#notpresent'                    |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_payload = payloads_array[0]
    * def delete_item_attr = payloads_array[1]
    * def upsert_item_attr = payloads_array[2]
    * def upsert_price_info_payload = payloads_array[3]
    * def epc_insert_promo = payloads_array[4]
    * def pricing_svc_payload = payloads_array[5]

    * def upc = upsert_price_info_payload.upc
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_item_attr, delete_price_info_payload, upsert_item_attr, upsert_price_info_payload, epc_insert_promo] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    * def pricingServiceResponse = pricingServiceCall.response[0]

    Then match pricingServiceResponse.itemId == upc
    And match pricingServiceResponse.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse.store.orderBy == orderByLowerCase
    And match pricingServiceResponse.store.sellBy == sellByLowerCase
    And match pricingServiceResponse.store.womenInfantChildFlg == upsert_price_info_payload.wicFl
    And match pricingServiceResponse.store.feeLinksCd == upsert_price_info_payload.depPluNo
    And match pricingServiceResponse.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse.store.tareWeightCd == upsert_price_info_payload.newTareCd
    And match pricingServiceResponse.store.restrictedSaleItemCd == upsert_price_info_payload.rstSlsCd
    And match pricingServiceResponse.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse.store.priceRequiredFlg == upsert_price_info_payload.prcReqFl
    And match pricingServiceResponse.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.store.source == "ngpp-ppcrealtimeprice"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.store.upcType == "BASE"
    And match pricingServiceResponse.store.eventType == "INSERT_PROMO"
    And match pricingServiceResponse.store.referenceNFor == upsert_price_info_payload.referenceNFor
    And match pricingServiceResponse.store.regular.unitPrice ==  +upsert_price_info_payload.regularPrice
    And match pricingServiceResponse.store.regular.nFor.count == +upsert_price_info_payload.regularNFor
    And match pricingServiceResponse.store.regular.nFor.price ==  +upsert_price_info_payload.regularPrice
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag
    And match pricingServiceResponse.store.electronicArticleSurveillanceCd == upsert_price_info_payload.easCd
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag
    And match pricingServiceResponse.store.promo.unitPrice ==  epc_insert_promo.emergencyPriceChanges[0].promoPrice
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse.store.promo.expirationDate, "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == epc_insert_promo.emergencyPriceChanges[0].promoExpirationDate
    * def actual_promo_effective_ts = parser.parseDate(pricingServiceResponse.store.promo.effectiveDate, "yyyy-MM-dd")
    * def expected_promo_effective_ts = parser.parseDate(epc_insert_promo.emergencyPriceChanges[0].timestamp, "yyyy-MM-dd")
    And match actual_promo_effective_ts == expected_promo_effective_ts
    And match pricingServiceResponse.store.promo.defaultPromoDescription == "$4.00"
    And match pricingServiceResponse.store.promo.equivalizedPriceUnit.unit  == "PER EACH"
    And match pricingServiceResponse.store.promo.equivalizedPriceUnit.denomination  == "CENT"
    And match pricingServiceResponse.store.promo.equivalizedPriceUnit.amount  == 0.0
    And match pricingServiceResponse.store.promo.nFor.count  == epc_insert_promo.emergencyPriceChanges[0].promoNFor
    And match pricingServiceResponse.store.promo.nFor.price  == epc_insert_promo.emergencyPriceChanges[0].promoPrice
    And match pricingServiceResponse.store.promo.linkedOfferCode  == epc_insert_promo.emergencyPriceChanges[0].linkedOffer
    And match pricingServiceResponse.store.electronicArticleSurveillanceCd == upsert_price_info_payload.easCd
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.offerCode == epc_insert_promo.emergencyPriceChanges[0].linkedOffer

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call(test_data_generator_path, { events: [delete_item_attr, delete_price_info_payload] })

  @regression
  Scenario: Validate store pricing for item with an EPC INSERT_LINKED_OFFER
    * table events
      | event                         | upc             | division      | store         | regularPrice  | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | referenceNFor | twoTierEligibleFlag | itemIds           | transactionDate              | itemId          | timestamp                                           | linkedOffer     | promoExpirationDate | cpurCoupon      | cpurExpDate                      | cpurCouponType | cpurRedPrice | cpurKma       | cpurDiv       |
      | 'DELETE_PRICE_INFO'           | '2025071500015' | '014'         | '00383'       | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '#notpresent'                | '#notpresent'   | '#notpresent'                                       | '#notpresent'   | '#notpresent'       | '#notpresent'   | '#notpresent'                    | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' |
      | 'DELETE_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '2025071500015'   | '#notpresent'                | '#notpresent'   | '#notpresent'                                       | '#notpresent'   | '#notpresent'       | '#notpresent'   | '#notpresent'                    | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' |
      | 'LINKED_OFFER_DELETE_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '#notpresent'                | '#notpresent'   | '#notpresent'                                       | '#notpresent'   | '#notpresent'       | '0010000099993' | '#notpresent'                    | '#notpresent'  | '#notpresent' | '014'         | '014'         |
      | 'UPSERT_ITEM_ATTR'            | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '#notpresent'                | '#notpresent'   | '#notpresent'                                       | '#notpresent'   | '#notpresent'       | '#notpresent'   | '#notpresent'                    | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '#notpresent'                | '#notpresent'   | '#notpresent'                                       | '#notpresent'   | '#notpresent'       | '0010000099993' | parser.getDate("yyyy-MM-dd", 30) | 'N'            | '10.0'        | '014'         | '014'         |
      | 'UPSERT_PRICE_INFO'           | '2025071500015' | '014'         | '00383'       | 25            | '1.0'             | null          | 'R014'        | 0             | 1             | 'N'                 | '#notpresent'     | '#notpresent'                | '#notpresent'   | '#notpresent'                                       | '#notpresent'   | '#notpresent'       | '#notpresent'   | '#notpresent'                    | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' |
      | 'INSERT_LINKED_OFFER'         | '#notpresent'   | '014'         | '00383'       | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'     | '#notpresent'                | '2025071500015' | parser.getDate("yyyy-MM-dd", -1) + "T19:51:50.311Z" | '0010000099993' | '#notpresent'       | '#notpresent'   | '#notpresent'                    | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' |
      | 'PRICING_SERVICE'             | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | ['2025071500015'] | parser.getDate("yyyy-MM-dd") | '#notpresent'   | '#notpresent'                                       | '#notpresent'   | '#notpresent'       | '#notpresent'   | '#notpresent'                    | '#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_payload = payloads_array[0]
    * def delete_item_attr = payloads_array[1]
    * def delete_linked_offer = payloads_array[2]
    * def upsert_item_attr = payloads_array[3]
    * def upsert_linked_offer = payloads_array[4]
    * def upsert_price_info_payload = payloads_array[5]
    * def insert_epc_linked_offer = payloads_array[6]
    * def pricing_svc_payload = payloads_array[7]

    * def upc = upsert_price_info_payload.upc
    * def linked_offer_cd = upsert_linked_offer.cpurCoupon
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(insert_epc_linked_offer.emergencyPriceChanges[0].timestamp, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd", "UTC")
    * def promo_expiration_date = upsert_linked_offer.cpurExpDate

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_item_attr, delete_price_info_payload, delete_linked_offer, upsert_item_attr, upsert_price_info_payload, upsert_linked_offer, insert_epc_linked_offer] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]

    Then match pricingServiceResponse.itemId == upc
    And match pricingServiceResponse.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse.store.orderBy == orderByLowerCase
    And match pricingServiceResponse.store.sellBy == sellByLowerCase
    And match pricingServiceResponse.store.womenInfantChildFlg == upsert_price_info_payload.wicFl
    And match pricingServiceResponse.store.feeLinksCd == upsert_price_info_payload.depPluNo
    And match pricingServiceResponse.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse.store.tareWeightCd == upsert_price_info_payload.newTareCd
    And match pricingServiceResponse.store.restrictedSaleItemCd == upsert_price_info_payload.rstSlsCd
    And match pricingServiceResponse.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse.store.priceRequiredFlg == upsert_price_info_payload.prcReqFl
    And match pricingServiceResponse.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.store.source == "ngpp-ppcrealtimeprice"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.store.upcType == "BASE"
    And match pricingServiceResponse.store.eventType == "INSERT_LINKED_OFFER"
    And match pricingServiceResponse.store.referenceNFor == upsert_price_info_payload.referenceNFor
    And match pricingServiceResponse.store.regular.unitPrice ==  upsert_price_info_payload.regularPrice
    And match pricingServiceResponse.store.regular.nFor.count == +upsert_price_info_payload.regularNFor
    And match pricingServiceResponse.store.regular.nFor.price ==  upsert_price_info_payload.regularPrice
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag
    And match pricingServiceResponse.store.promo.unitPrice ==  +upsert_linked_offer.cpurRedPrice1
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse.store.promo.expirationDate, "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == upsert_linked_offer.cpurExpDate
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse.store.promo.effectiveDate, "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse.store.promo.defaultPromoDescription == "$1.99"
    And match pricingServiceResponse.store.promo.equivalizedPriceUnit.unit  == "PER EACH"
    And match pricingServiceResponse.store.promo.equivalizedPriceUnit.denomination  == "CENT"
    And match pricingServiceResponse.store.promo.equivalizedPriceUnit.amount  == 0.0
    And match pricingServiceResponse.store.promo.nFor.count  == +upsert_linked_offer.cpurRedQty
    And match pricingServiceResponse.store.promo.nFor.price  == +upsert_linked_offer.cpurRedPrice1
    And match pricingServiceResponse.store.promo.linkedOfferCode  == linked_offer_cd
    And match pricingServiceResponse.store.offerCode == linked_offer_cd
    And match pricingServiceResponse.store.electronicArticleSurveillanceCd == upsert_price_info_payload.easCd
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call(test_data_generator_path, { events: [delete_item_attr, delete_price_info_payload, delete_linked_offer] })

  @regression
  Scenario: Validate store pricing for item with an EPC DELETE_PROMO
    * table events
      | event               | upc             | division      | store         | regularPrice  | promoPrice    | promoNFor     | maxCpnQty     | cpnNo           | referencePriceAmt | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | easCd         | promoEffectiveDate               | promoExpirationDate              | itemIds           | linkedOffer     | transactionDate              | itemId          | timestamp                                           | sell_by       | order_by      |
      | 'DELETE_PRICE_INFO' | '2025071500016' | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                    | '#notpresent'                    | '#notpresent'     | '#notpresent'   | '#notpresent'                | '#notpresent'   | '#notpresent'                                       | '#notpresent' | '#notpresent' |
      | 'DELETE_ITEM_ATTR'  | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                    | '#notpresent'                    | '2025071500016'   | '#notpresent'   | '#notpresent'                | '#notpresent'   | '#notpresent'                                       | '#notpresent' | '#notpresent' |
      | 'UPSERT_ITEM_ATTR'  | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                    | '#notpresent'                    | '#notpresent'     | '#notpresent'   | '#notpresent'                | '#notpresent'   | '#notpresent'                                       | 'unit'        | 'unit'        |
      | 'UPSERT_PRICE_INFO' | '2025071500016' | '014'         | '00383'       | 9.99          | 15.50         | 2             | 99            | '0010000099993' | '0.0'             | null          | 'PFS1'        | 1             | "Y"           | "Y"           | 1             | null          | parser.getDate("MM/dd/yyyy", -1) | parser.getDate("MM/dd/yyyy", 30) | '#notpresent'     | '#notpresent'   | '#notpresent'                | '#notpresent'   | '#notpresent'                                       | '#notpresent' | '#notpresent' |
      | 'DELETE_PROMO'      | '#notpresent'   | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                    | '#notpresent'                    | '#notpresent'     | '0010000099993' | '#notpresent'                | '2025071500016' | parser.getDate("yyyy-MM-dd", -1) + "T19:51:50.311Z" | '#notpresent' | '#notpresent' |
      | 'PRICING_SERVICE'   | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                    | '#notpresent'                    | ['2025071500016'] | '#notpresent'   | parser.getDate("yyyy-MM-dd") | '#notpresent'   | '#notpresent'                                       | '#notpresent' | '#notpresent' |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_payload = payloads_array[0]
    * def delete_item_attr = payloads_array[1]
    * def upsert_item_attr = payloads_array[2]
    * def upsert_price_info_payload = payloads_array[3]
    * def epc_delete_promo = payloads_array[4]
    * def pricing_svc_payload = payloads_array[5]

    * def upc = upsert_price_info_payload.upc
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_item_attr, delete_price_info_payload, upsert_item_attr, upsert_price_info_payload, epc_delete_promo] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]

    Then match pricingServiceResponse.itemId == upc
    And match pricingServiceResponse.store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse.store.orderBy == orderByLowerCase
    And match pricingServiceResponse.store.sellBy == sellByLowerCase
    And match pricingServiceResponse.store.womenInfantChildFlg == upsert_price_info_payload.wicFl
    And match pricingServiceResponse.store.feeLinksCd == upsert_price_info_payload.depPluNo
    And match pricingServiceResponse.store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse.store.tareWeightCd == upsert_price_info_payload.newTareCd
    And match pricingServiceResponse.store.restrictedSaleItemCd == upsert_price_info_payload.rstSlsCd
    And match pricingServiceResponse.store.quantityRequiredFlg == "N"
    And match pricingServiceResponse.store.priceRequiredFlg == upsert_price_info_payload.prcReqFl
    And match pricingServiceResponse.store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse.store.source == "ngpp-ppcrealtimeprice"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.store.upcType == "BASE"
    And match pricingServiceResponse.store.eventType == "DELETE_PROMO"
    And match pricingServiceResponse.store.referenceNFor == upsert_price_info_payload.referenceNFor
    And match pricingServiceResponse.store.regular.unitPrice ==  upsert_price_info_payload.regularPrice
    And match pricingServiceResponse.store.regular.nFor.count == +upsert_price_info_payload.regularNFor
    And match pricingServiceResponse.store.regular.nFor.price ==  upsert_price_info_payload.regularPrice
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag
    And match pricingServiceResponse.store.electronicArticleSurveillanceCd == upsert_price_info_payload.easCd
    And match pricingServiceResponse.store.labelCode == upsert_price_info_payload.labelCode
    And match pricingServiceResponse.store.twoTierEligibleFlag == upsert_price_info_payload.twoTierEligibleFlag

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call(test_data_generator_path, { events: [delete_item_attr, delete_price_info_payload] })

  @regression
  Scenario: Validate store pricing displays 'calculatedReferenceUnitPrice' when 2T item and exlcluding for non 2T items
    * table events
      | event               | upc             | division | store   | regularPrice  | referencePriceAmt | labelCode     | untFtrAm      | referenceNFor | twoTierEligibleFlag | itemIds                           | transactionDate              |
      | 'DELETE_PRICE_INFO' | '2025090200000' | '014'    | '00383' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'                     | '#notpresent'                |
      | 'DELETE_PRICE_INFO' | '2025090200001' | '014'    | '00383' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'                     | '#notpresent'                |
      | 'UPSERT_PRICE_INFO' | '2025090200000' | '014'    | '00383' | 19.99         | '25.0'            | 'TWTR'        | 0             | 1             | 'Y'                 | '#notpresent'                     | '#notpresent'                |
      | 'UPSERT_PRICE_INFO' | '2025090200001' | '014'    | '00383' | 22.95         | '#notpresent'     | 'R014'        | 0             | 0             | 'N'                 | '#notpresent'                     | '#notpresent'                |
      | 'PRICING_SERVICE'   | '#notpresent'   | '014'    | '00383' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | ['2025090200000','2025090200001'] | parser.getDate("yyyy-MM-dd") |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_2t = payloads_array[0]
    * def delete_price_info_non_2t = payloads_array[1]
    * def upsert_price_info_2t = payloads_array[2]
    * def upsert_price_info_non_2t = payloads_array[3]
    * def pricing_svc_payload = payloads_array[4]

    * def upc_2t = upsert_price_info_2t.upc
    * def upc_non_2t = upsert_price_info_non_2t.upc
    * def division = upsert_price_info_2t.division
    * def store = upsert_price_info_2t.store
    * def effective_date = parser.parseDate(upsert_price_info_2t.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info_2t, delete_price_info_non_2t, upsert_price_info_2t, upsert_price_info_non_2t] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce pricing service call and store Pricing Service response in a variable
    And def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    * def pricing_response = karate.sort(pricingServiceCall.response, x => x.itemId)
    And def pricing_response_2t = pricing_response[0]
    And def pricing_response_non_2t = pricing_response[1]

    Then match pricing_response_2t.itemId == upc_2t
    And match pricing_response_2t.store.displayTemplate == "WhiteTag"
    And match pricing_response_2t.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricing_response_2t.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricing_response_2t.store.regular.unitPrice ==  upsert_price_info_2t.regularPrice
    And match pricing_response_2t.store.regular.equivalizedPriceUnit.unit ==  "PER EACH"
    And match pricing_response_2t.store.regular.equivalizedPriceUnit.denomination ==  "CENT"
    And match pricing_response_2t.store.regular.equivalizedPriceUnit.amount ==  0.00
    And match pricing_response_2t.store.regular.nFor.count == +upsert_price_info_2t.regularNFor
    And match pricing_response_2t.store.regular.nFor.price == upsert_price_info_2t.regularPrice
    And match pricing_response_2t.store.orderBy == ""
    And match pricing_response_2t.store.sellBy == ""
    And match pricing_response_2t.store.electronicArticleSurveillanceCd == upsert_price_info_2t.easCd
    And match pricing_response_2t.store.womenInfantChildFlg == upsert_price_info_2t.wicFl
    And match pricing_response_2t.store.feeLinksCd == upsert_price_info_2t.depPluNo
    And match pricing_response_2t.store.healthSavingAccountFlag == "N"
    And match pricing_response_2t.store.tareWeightCd == upsert_price_info_2t.newTareCd
    And match pricing_response_2t.store.restrictedSaleItemCd == upsert_price_info_2t.rstSlsCd
    And match pricing_response_2t.store.quantityRequiredFlg == "N"
    And match pricing_response_2t.store.priceRequiredFlg == upsert_price_info_2t.prcReqFl
    And match pricing_response_2t.store.inStorePriceChangeFlg == "N"
    And match pricing_response_2t.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricing_response_2t.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricing_response_2t.store.upcType == "BASE"
    And match pricing_response_2t.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricing_response_2t.store.referenceNFor == upsert_price_info_2t.referenceNFor
    And match pricing_response_2t.store.referencePrice == +upsert_price_info_2t.referencePriceAmt
    And match pricing_response_2t.store.labelCode == upsert_price_info_2t.labelCode
    And match pricing_response_2t.store.twoTierEligibleFlag == upsert_price_info_2t.twoTierEligibleFlag
    And match pricing_response_2t.store.calculatedReferenceUnitPrice == (+upsert_price_info_2t.referencePriceAmt/+upsert_price_info_2t.referenceNFor)

    And match pricing_response_non_2t.itemId == upc_non_2t
    And match pricing_response_non_2t.store.displayTemplate == "WhiteTag"
    And match pricing_response_non_2t.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricing_response_non_2t.store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricing_response_non_2t.store.regular.unitPrice ==  upsert_price_info_non_2t.regularPrice
    And match pricing_response_non_2t.store.regular.equivalizedPriceUnit.unit ==  "PER EACH"
    And match pricing_response_non_2t.store.regular.equivalizedPriceUnit.denomination ==  "CENT"
    And match pricing_response_non_2t.store.regular.equivalizedPriceUnit.amount ==  0.00
    And match pricing_response_non_2t.store.regular.nFor.count == +upsert_price_info_non_2t.regularNFor
    And match pricing_response_non_2t.store.regular.nFor.price == upsert_price_info_non_2t.regularPrice
    And match pricing_response_non_2t.store.orderBy == ""
    And match pricing_response_non_2t.store.sellBy == ""
    And match pricing_response_non_2t.store.electronicArticleSurveillanceCd == upsert_price_info_non_2t.easCd
    And match pricing_response_non_2t.store.womenInfantChildFlg == upsert_price_info_non_2t.wicFl
    And match pricing_response_non_2t.store.feeLinksCd == upsert_price_info_non_2t.depPluNo
    And match pricing_response_non_2t.store.healthSavingAccountFlag == "N"
    And match pricing_response_non_2t.store.tareWeightCd == upsert_price_info_non_2t.newTareCd
    And match pricing_response_non_2t.store.restrictedSaleItemCd == upsert_price_info_non_2t.rstSlsCd
    And match pricing_response_non_2t.store.quantityRequiredFlg == "N"
    And match pricing_response_non_2t.store.priceRequiredFlg == upsert_price_info_non_2t.prcReqFl
    And match pricing_response_non_2t.store.inStorePriceChangeFlg == "N"
    And match pricing_response_non_2t.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricing_response_non_2t.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricing_response_non_2t.store.upcType == "BASE"
    And match pricing_response_non_2t.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricing_response_non_2t.store.labelCode == upsert_price_info_non_2t.labelCode
    And match pricing_response_non_2t.store.twoTierEligibleFlag == upsert_price_info_non_2t.twoTierEligibleFlag

    #Cleaning out the existing data from store_price
    * karate.call(test_data_generator_path, { events: [delete_price_info_2t, delete_price_info_non_2t] })

  @regression
  Scenario: Verify store pricing displays 'calculatedReferenceUnitPrice' for 2 different items with 2T pricing
    * table events
      | event               | upc             | division      | store   | regularPrice  | referencePriceAmt | labelCode     | untFtrAm      | referenceNFor | twoTierEligibleFlag | itemIds                           | transactionDate              |
      | 'DELETE_PRICE_INFO' | '2025090200002' | '014'         | '00383' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'                     | '#notpresent'                |
      | 'DELETE_PRICE_INFO' | '2025090200003' | '014'         | '00383' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'                     | '#notpresent'                |
      | 'UPSERT_PRICE_INFO' | '2025090200002' | '014'         | '00383' | 15.99         | '17.00'           | 'TWTR'        | 0             | 1             | 'Y'                 | '#notpresent'                     | '#notpresent'                |
      | 'UPSERT_PRICE_INFO' | '2025090200003' | '014'         | '00383' | 11.99         | '14.15'           | 'TWTR'        | 0             | 1             | 'Y'                 | '#notpresent'                     | '#notpresent'                |
      | 'PRICING_SERVICE'   | '#notpresent'   | '#notpresent' | '00383' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | ['2025090200002','2025090200003'] | parser.getDate("yyyy-MM-dd") |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_1 = payloads_array[0]
    * def delete_price_info_2 = payloads_array[1]
    * def upsert_price_info_1 = payloads_array[2]
    * def upsert_price_info_2 = payloads_array[3]
    * def pricing_svc_payload = payloads_array[4]

    * def upc_1 = upsert_price_info_1.upc
    * def upc_2 = upsert_price_info_2.upc
    * def division = upsert_price_info_1.division
    * def store = upsert_price_info_1.store
    * def effective_date = parser.parseDate(upsert_price_info_1.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info_1, delete_price_info_2, upsert_price_info_1, upsert_price_info_2] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    * def pricing_response = karate.sort(pricingServiceCall.response, x => x.itemId)
    And def pricing_response_1 = pricing_response[0]
    And def pricing_response_2 = pricing_response[1]

    Then match pricing_response_1.itemId == upc_1
    And match pricing_response_1.store.displayTemplate == "WhiteTag"
    And match pricing_response_1.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricing_response_1.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricing_response_1.store.regular.unitPrice ==  upsert_price_info_1.regularPrice
    And match pricing_response_1.store.regular.equivalizedPriceUnit.unit ==  "PER EACH"
    And match pricing_response_1.store.regular.equivalizedPriceUnit.denomination ==  "CENT"
    And match pricing_response_1.store.regular.equivalizedPriceUnit.amount ==  0.00
    And match pricing_response_1.store.regular.nFor.count == +upsert_price_info_1.regularNFor
    And match pricing_response_1.store.regular.nFor.price == upsert_price_info_1.regularPrice
    And match pricing_response_1.store.orderBy == ""
    And match pricing_response_1.store.sellBy == ""
    And match pricing_response_1.store.electronicArticleSurveillanceCd == upsert_price_info_1.easCd
    And match pricing_response_1.store.womenInfantChildFlg == upsert_price_info_1.wicFl
    And match pricing_response_1.store.feeLinksCd == upsert_price_info_1.depPluNo
    And match pricing_response_1.store.healthSavingAccountFlag == "N"
    And match pricing_response_1.store.tareWeightCd == upsert_price_info_1.newTareCd
    And match pricing_response_1.store.restrictedSaleItemCd == upsert_price_info_1.rstSlsCd
    And match pricing_response_1.store.quantityRequiredFlg == "N"
    And match pricing_response_1.store.priceRequiredFlg == upsert_price_info_1.prcReqFl
    And match pricing_response_1.store.inStorePriceChangeFlg == "N"
    And match pricing_response_1.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricing_response_1.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricing_response_1.store.upcType == "BASE"
    And match pricing_response_1.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricing_response_1.store.referenceNFor == upsert_price_info_1.referenceNFor
    And match pricing_response_1.store.referencePrice == +upsert_price_info_1.referencePriceAmt
    And match pricing_response_1.store.labelCode == upsert_price_info_1.labelCode
    And match pricing_response_1.store.twoTierEligibleFlag == upsert_price_info_1.twoTierEligibleFlag
    And match pricing_response_1.store.calculatedReferenceUnitPrice == (+upsert_price_info_1.referencePriceAmt/+upsert_price_info_1.referenceNFor)

    Then match pricing_response_2.itemId == upc_2
    And match pricing_response_2.store.displayTemplate == "WhiteTag"
    And match pricing_response_2.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricing_response_2.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricing_response_2.store.regular.unitPrice ==  upsert_price_info_2.regularPrice
    And match pricing_response_2.store.regular.equivalizedPriceUnit.unit ==  "PER EACH"
    And match pricing_response_2.store.regular.equivalizedPriceUnit.denomination ==  "CENT"
    And match pricing_response_2.store.regular.equivalizedPriceUnit.amount ==  0.00
    And match pricing_response_2.store.regular.nFor.count == +upsert_price_info_2.regularNFor
    And match pricing_response_2.store.regular.nFor.price == upsert_price_info_2.regularPrice
    And match pricing_response_2.store.orderBy == ""
    And match pricing_response_2.store.sellBy == ""
    And match pricing_response_2.store.electronicArticleSurveillanceCd == upsert_price_info_2.easCd
    And match pricing_response_2.store.womenInfantChildFlg == upsert_price_info_2.wicFl
    And match pricing_response_2.store.feeLinksCd == upsert_price_info_2.depPluNo
    And match pricing_response_2.store.healthSavingAccountFlag == "N"
    And match pricing_response_2.store.tareWeightCd == upsert_price_info_2.newTareCd
    And match pricing_response_2.store.restrictedSaleItemCd == upsert_price_info_2.rstSlsCd
    And match pricing_response_2.store.quantityRequiredFlg == "N"
    And match pricing_response_2.store.priceRequiredFlg == upsert_price_info_2.prcReqFl
    And match pricing_response_2.store.inStorePriceChangeFlg == "N"
    And match pricing_response_2.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricing_response_2.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricing_response_2.store.upcType == "BASE"
    And match pricing_response_2.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricing_response_2.store.referenceNFor == upsert_price_info_2.referenceNFor
    And match pricing_response_2.store.referencePrice == +upsert_price_info_2.referencePriceAmt
    And match pricing_response_2.store.labelCode == upsert_price_info_2.labelCode
    And match pricing_response_2.store.twoTierEligibleFlag == upsert_price_info_2.twoTierEligibleFlag
    And match pricing_response_2.store.calculatedReferenceUnitPrice == (+upsert_price_info_2.referencePriceAmt/+upsert_price_info_2.referenceNFor)

    #Cleaning out the existing data from store_price
    * karate.call(test_data_generator_path, { events: [delete_price_info_1, delete_price_info_2] })

  @regression
  Scenario: Verify store pricing displays 'calculatedReferenceUnitPrice' for item with current and future effective date
    * table events
      | event               | upc             | division | store   | regularPrice  | referencePriceAmt | labelCode     | untFtrAm      | referenceNFor | twoTierEligibleFlag | effDate                          | itemIds           | transactionDate              | giveAllPrices |
      | 'DELETE_PRICE_INFO' | '2025090200004' | '014'    | '00383' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'                    | '#notpresent'     | '#notpresent'                | '#notpresent' |
      | 'UPSERT_PRICE_INFO' | '2025090200004' | '014'    | '00383' | 15.99         | '#notpresent'     | null          | 0             | 0             | 'N'                 | parser.getDate("MM/dd/yyyy", 1)  | '#notpresent'     | '#notpresent'                | '#notpresent' |
      | 'UPSERT_PRICE_INFO' | '2025090200004' | '014'    | '00383' | 11.99         | '14.15'           | 'TWTR'        | 0             | 1             | 'Y'                 | parser.getDate("MM/dd/yyyy", 10) | '#notpresent'     | '#notpresent'                | '#notpresent' |
      | 'PRICING_SERVICE'   | '#notpresent'   | '014'    | '00383' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'                    | ['2025090200004'] | parser.getDate("yyyy-MM-dd") | true          |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def upsert_price_info_non_2t = payloads_array[1]
    * def upsert_price_info_2t = payloads_array[2]
    * def pricing_svc_payload = payloads_array[3]

    * def upc = upsert_price_info_non_2t.upc
    * def division = upsert_price_info_non_2t.division
    * def store = upsert_price_info_non_2t.store
    * def effective_date_non_2t = parser.parseDate(upsert_price_info_non_2t.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_2t = parser.parseDate(upsert_price_info_2t.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, upsert_price_info_2t, upsert_price_info_non_2t] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricing_response = karate.sort(pricingServiceCall.response, x => x.itemId)[0]

    Then match pricing_response.itemId == upc
    And match pricing_response.storePrices[0].displayTemplate == "WhiteTag"
    And match pricing_response.storePrices[0].location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricing_response.storePrices[0].price.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date_non_2t
    And match pricing_response.storePrices[0].price.regular.unitPrice ==  upsert_price_info_non_2t.regularPrice
    And match pricing_response.storePrices[0].price.regular.equivalizedPriceUnit.unit ==  "PER EACH"
    And match pricing_response.storePrices[0].price.regular.equivalizedPriceUnit.denomination ==  "CENT"
    And match pricing_response.storePrices[0].price.regular.equivalizedPriceUnit.amount ==  0.00
    And match pricing_response.storePrices[0].price.regular.nFor.count == +upsert_price_info_non_2t.regularNFor
    And match pricing_response.storePrices[0].price.regular.nFor.price == upsert_price_info_non_2t.regularPrice
    And match pricing_response.storePrices[0].orderBy == ""
    And match pricing_response.storePrices[0].sellBy == ""
    And match pricing_response.storePrices[0].electronicArticleSurveillanceCd == upsert_price_info_non_2t.easCd
    And match pricing_response.storePrices[0].womenInfantChildFlg == upsert_price_info_non_2t.wicFl
    And match pricing_response.storePrices[0].feeLinksCd == upsert_price_info_non_2t.depPluNo
    And match pricing_response.storePrices[0].healthSavingAccountFlag == "N"
    And match pricing_response.storePrices[0].tareWeightCd == upsert_price_info_non_2t.newTareCd
    And match pricing_response.storePrices[0].restrictedSaleItemCd == upsert_price_info_non_2t.rstSlsCd
    And match pricing_response.storePrices[0].quantityRequiredFlg == "N"
    And match pricing_response.storePrices[0].priceRequiredFlg == upsert_price_info_non_2t.prcReqFl
    And match pricing_response.storePrices[0].inStorePriceChangeFlg == "N"
    And match pricing_response.storePrices[0].source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricing_response.storePrices[0].modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricing_response.storePrices[0].upcType == "BASE"
    And match pricing_response.storePrices[0].eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricing_response.storePrices[0].labelCode == upsert_price_info_non_2t.labelCode
    And match pricing_response.storePrices[0].twoTierEligibleFlag == upsert_price_info_non_2t.twoTierEligibleFlag

    Then match pricing_response.itemId == upc
    And match pricing_response.storePrices[1].displayTemplate == "WhiteTag"
    And match pricing_response.storePrices[1].location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricing_response.storePrices[1].price.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date_2t
    And match pricing_response.storePrices[1].price.regular.unitPrice ==  upsert_price_info_2t.regularPrice
    And match pricing_response.storePrices[1].price.regular.equivalizedPriceUnit.unit ==  "PER EACH"
    And match pricing_response.storePrices[1].price.regular.equivalizedPriceUnit.denomination ==  "CENT"
    And match pricing_response.storePrices[1].price.regular.equivalizedPriceUnit.amount ==  0.00
    And match pricing_response.storePrices[1].price.regular.nFor.count == +upsert_price_info_2t.regularNFor
    And match pricing_response.storePrices[1].price.regular.nFor.price == upsert_price_info_2t.regularPrice
    And match pricing_response.storePrices[1].orderBy == ""
    And match pricing_response.storePrices[1].sellBy == ""
    And match pricing_response.storePrices[1].electronicArticleSurveillanceCd == upsert_price_info_2t.easCd
    And match pricing_response.storePrices[1].womenInfantChildFlg == upsert_price_info_2t.wicFl
    And match pricing_response.storePrices[1].feeLinksCd == upsert_price_info_2t.depPluNo
    And match pricing_response.storePrices[1].healthSavingAccountFlag == "N"
    And match pricing_response.storePrices[1].tareWeightCd == upsert_price_info_2t.newTareCd
    And match pricing_response.storePrices[1].restrictedSaleItemCd == upsert_price_info_2t.rstSlsCd
    And match pricing_response.storePrices[1].quantityRequiredFlg == "N"
    And match pricing_response.storePrices[1].priceRequiredFlg == upsert_price_info_2t.prcReqFl
    And match pricing_response.storePrices[1].inStorePriceChangeFlg == "N"
    And match pricing_response.storePrices[1].source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricing_response.storePrices[1].modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricing_response.storePrices[1].upcType == "BASE"
    And match pricing_response.storePrices[1].eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricing_response.storePrices[1].referenceNFor == upsert_price_info_2t.referenceNFor
    And match pricing_response.storePrices[1].referencePrice == +upsert_price_info_2t.referencePriceAmt
    And match pricing_response.storePrices[1].labelCode == upsert_price_info_2t.labelCode
    And match pricing_response.storePrices[1].twoTierEligibleFlag == upsert_price_info_2t.twoTierEligibleFlag
    And match pricing_response.storePrices[1].calculatedReferenceUnitPrice == (+upsert_price_info_2t.referencePriceAmt/+upsert_price_info_2t.referenceNFor)

    #Cleaning out the existing data from store_price
    * karate.call(test_data_generator_path, { events: [delete_price_info] })

  @regression
  Scenario: Verify store pricing displayes 'calculatedReferenceUnitPrice' for tiem without current price but returning future price
    * table events
      | event               | upc             | division | store   | regularPrice  | referencePriceAmt | labelCode     | untFtrAm      | referenceNFor | twoTierEligibleFlag | effDate                          | itemIds           | transactionDate                  | giveAllPrices |
      | 'DELETE_PRICE_INFO' | '2025090200005' | '014'    | '00383' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'                    | '#notpresent'     | '#notpresent'                    | '#notpresent' |
      | 'UPSERT_PRICE_INFO' | '2025090200005' | '014'    | '00383' | 11.99         | '14.15'           | 'TWTR'        | 0             | 1             | 'Y'                 | parser.getDate("MM/dd/yyyy", -1) | '#notpresent'     | '#notpresent'                    | '#notpresent' |
      | 'UPSERT_PRICE_INFO' | '2025090200005' | '014'    | '00383' | 15.99         | '#notpresent'     | null          | 0             | 0             | 'N'                 | parser.getDate("MM/dd/yyyy", 10) | '#notpresent'     | '#notpresent'                    | '#notpresent' |
      | 'PRICING_SERVICE'   | '#notpresent'   | '014'    | '00383' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'                    | ['2025090200005'] | parser.getDate("yyyy-MM-dd", -2) | true          |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def upsert_price_info_2t = payloads_array[1]
    * def upsert_price_info_non_2t = payloads_array[2]
    * def pricing_svc_payload = payloads_array[3]

    * def upc = upsert_price_info_non_2t.upc
    * def division = upsert_price_info_2t.division
    * def store = upsert_price_info_2t.store
    * def effective_date_2t = parser.parseDate(upsert_price_info_2t.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_non_2t = parser.parseDate(upsert_price_info_non_2t.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, upsert_price_info_2t, upsert_price_info_non_2t] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricing_response = karate.sort(pricingServiceCall.response, x => x.itemId)[0]

    Then match pricing_response.itemId == upc
    And match pricing_response.storePrices[0].displayTemplate == "WhiteTag"
    And match pricing_response.storePrices[0].location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricing_response.storePrices[0].price.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date_2t
    And match pricing_response.storePrices[0].price.regular.unitPrice ==  upsert_price_info_2t.regularPrice
    And match pricing_response.storePrices[0].price.regular.equivalizedPriceUnit.unit ==  "PER EACH"
    And match pricing_response.storePrices[0].price.regular.equivalizedPriceUnit.denomination ==  "CENT"
    And match pricing_response.storePrices[0].price.regular.equivalizedPriceUnit.amount ==  0.00
    And match pricing_response.storePrices[0].price.regular.nFor.count == +upsert_price_info_2t.regularNFor
    And match pricing_response.storePrices[0].price.regular.nFor.price == upsert_price_info_2t.regularPrice
    And match pricing_response.storePrices[0].orderBy == ""
    And match pricing_response.storePrices[0].sellBy == ""
    And match pricing_response.storePrices[0].electronicArticleSurveillanceCd == upsert_price_info_2t.easCd
    And match pricing_response.storePrices[0].womenInfantChildFlg == upsert_price_info_2t.wicFl
    And match pricing_response.storePrices[0].feeLinksCd == upsert_price_info_2t.depPluNo
    And match pricing_response.storePrices[0].healthSavingAccountFlag == "N"
    And match pricing_response.storePrices[0].tareWeightCd == upsert_price_info_2t.newTareCd
    And match pricing_response.storePrices[0].restrictedSaleItemCd == upsert_price_info_2t.rstSlsCd
    And match pricing_response.storePrices[0].quantityRequiredFlg == "N"
    And match pricing_response.storePrices[0].priceRequiredFlg == upsert_price_info_2t.prcReqFl
    And match pricing_response.storePrices[0].inStorePriceChangeFlg == "N"
    And match pricing_response.storePrices[0].source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricing_response.storePrices[0].modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricing_response.storePrices[0].upcType == "BASE"
    And match pricing_response.storePrices[0].eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricing_response.storePrices[0].referenceNFor == upsert_price_info_2t.referenceNFor
    And match pricing_response.storePrices[0].referencePrice == +upsert_price_info_2t.referencePriceAmt
    And match pricing_response.storePrices[0].labelCode == upsert_price_info_2t.labelCode
    And match pricing_response.storePrices[0].twoTierEligibleFlag == upsert_price_info_2t.twoTierEligibleFlag
    And match pricing_response.storePrices[0].calculatedReferenceUnitPrice == (+upsert_price_info_2t.referencePriceAmt/+upsert_price_info_2t.referenceNFor)

    Then match pricing_response.itemId == upc
    And match pricing_response.storePrices[1].displayTemplate == "WhiteTag"
    And match pricing_response.storePrices[1].location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricing_response.storePrices[1].price.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date_non_2t
    And match pricing_response.storePrices[1].price.regular.unitPrice ==  upsert_price_info_non_2t.regularPrice
    And match pricing_response.storePrices[1].price.regular.equivalizedPriceUnit.unit ==  "PER EACH"
    And match pricing_response.storePrices[1].price.regular.equivalizedPriceUnit.denomination ==  "CENT"
    And match pricing_response.storePrices[1].price.regular.equivalizedPriceUnit.amount ==  0.00
    And match pricing_response.storePrices[1].price.regular.nFor.count == +upsert_price_info_non_2t.regularNFor
    And match pricing_response.storePrices[1].price.regular.nFor.price == upsert_price_info_non_2t.regularPrice
    And match pricing_response.storePrices[1].orderBy == ""
    And match pricing_response.storePrices[1].sellBy == ""
    And match pricing_response.storePrices[1].electronicArticleSurveillanceCd == upsert_price_info_non_2t.easCd
    And match pricing_response.storePrices[1].womenInfantChildFlg == upsert_price_info_non_2t.wicFl
    And match pricing_response.storePrices[1].feeLinksCd == upsert_price_info_non_2t.depPluNo
    And match pricing_response.storePrices[1].healthSavingAccountFlag == "N"
    And match pricing_response.storePrices[1].tareWeightCd == upsert_price_info_non_2t.newTareCd
    And match pricing_response.storePrices[1].restrictedSaleItemCd == upsert_price_info_non_2t.rstSlsCd
    And match pricing_response.storePrices[1].quantityRequiredFlg == "N"
    And match pricing_response.storePrices[1].priceRequiredFlg == upsert_price_info_non_2t.prcReqFl
    And match pricing_response.storePrices[1].inStorePriceChangeFlg == "N"
    And match pricing_response.storePrices[1].source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricing_response.storePrices[1].modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricing_response.storePrices[1].upcType == "BASE"
    And match pricing_response.storePrices[1].eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricing_response.storePrices[1].labelCode == upsert_price_info_non_2t.labelCode
    And match pricing_response.storePrices[1].twoTierEligibleFlag == upsert_price_info_non_2t.twoTierEligibleFlag

    #Cleaning out the existing data from store_price
    * karate.call(test_data_generator_path, { events: [delete_price_info] })

  @regression
  Scenario: Verify store pricing displays calculatedReferenceUnitPrice for non-2t
    * table events
      | event               | upc             | division | store   | regularPrice  | labelCode     | untFtrAm      | referenceNFor | twoTierEligibleFlag | effDate                          | itemIds           | transactionDate              |
      | 'DELETE_PRICE_INFO' | '2025090200006' | '014'    | '00383' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'                    | '#notpresent'     | '#notpresent'                |
      | 'UPSERT_PRICE_INFO' | '2025090200006' | '014'    | '00383' | 15.99         | null          | 0             | 0             | 'N'                 | parser.getDate("MM/dd/yyyy", -1) | '#notpresent'     | '#notpresent'                |
      | 'PRICING_SERVICE'   | '#notpresent'   | '014'    | '00383' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'                    | ['2025090200006'] | parser.getDate("yyyy-MM-dd") |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def upsert_price_info = payloads_array[1]
    * def pricing_svc_payload = payloads_array[2]

    * def upc = upsert_price_info.upc
    * def division = upsert_price_info.division
    * def store = upsert_price_info.store
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, upsert_price_info] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricing_response = karate.sort(pricingServiceCall.response, x => x.itemId)[0]

    Then match pricing_response.itemId == upc
    And match pricing_response.store.displayTemplate == "WhiteTag"
    And match pricing_response.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricing_response.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricing_response.store.regular.unitPrice ==  upsert_price_info.regularPrice
    And match pricing_response.store.regular.equivalizedPriceUnit.unit ==  "PER EACH"
    And match pricing_response.store.regular.equivalizedPriceUnit.denomination ==  "CENT"
    And match pricing_response.store.regular.equivalizedPriceUnit.amount ==  0.00
    And match pricing_response.store.regular.nFor.count == +upsert_price_info.regularNFor
    And match pricing_response.store.regular.nFor.price == upsert_price_info.regularPrice
    And match pricing_response.store.orderBy == ""
    And match pricing_response.store.sellBy == ""
    And match pricing_response.store.electronicArticleSurveillanceCd == upsert_price_info.easCd
    And match pricing_response.store.womenInfantChildFlg == upsert_price_info.wicFl
    And match pricing_response.store.feeLinksCd == upsert_price_info.depPluNo
    And match pricing_response.store.healthSavingAccountFlag == "N"
    And match pricing_response.store.tareWeightCd == upsert_price_info.newTareCd
    And match pricing_response.store.restrictedSaleItemCd == upsert_price_info.rstSlsCd
    And match pricing_response.store.quantityRequiredFlg == "N"
    And match pricing_response.store.priceRequiredFlg == upsert_price_info.prcReqFl
    And match pricing_response.store.inStorePriceChangeFlg == "N"
    And match pricing_response.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricing_response.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricing_response.store.upcType == "BASE"
    And match pricing_response.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricing_response.store.labelCode == upsert_price_info.labelCode
    And match pricing_response.store.twoTierEligibleFlag == upsert_price_info.twoTierEligibleFlag

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call(test_data_generator_path, { events: [delete_price_info] })

  @regression
  Scenario: Verify store pricing displays calculatedReferenceUnitPrice for item with 2t pricing
    * table events
      | event               | upc             | division      | store   | regularPrice  | referencePriceAmt | labelCode     | untFtrAm      | referenceNFor | twoTierEligibleFlag | effDate                          | itemIds           | transactionDate              |
      | 'DELETE_PRICE_INFO' | '2025090200007' | '014'         | '00383' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'                    | '#notpresent'     | '#notpresent'                |
      | 'UPSERT_PRICE_INFO' | '2025090200007' | '014'         | '00383' | 11.99         | '14.15'           | 'TWTR'        | 0             | 1             | 'Y'                 | parser.getDate("MM/dd/yyyy", -1) | '#notpresent'     | '#notpresent'                |
      | 'PRICING_SERVICE'   | '#notpresent'   | '#notpresent' | '00383' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'                    | ['2025090200007'] | parser.getDate("yyyy-MM-dd") |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def upsert_price_info = payloads_array[1]
    * def pricing_svc_payload = payloads_array[2]

    * def upc = upsert_price_info.upc
    * def division = upsert_price_info.division
    * def store = upsert_price_info.store
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, upsert_price_info] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricing_response = karate.sort(pricingServiceCall.response, x => x.itemId)[0]

    Then match pricing_response.itemId == upc
    And match pricing_response.store.displayTemplate == "WhiteTag"
    And match pricing_response.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricing_response.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricing_response.store.regular.unitPrice ==  upsert_price_info.regularPrice
    And match pricing_response.store.regular.equivalizedPriceUnit.unit ==  "PER EACH"
    And match pricing_response.store.regular.equivalizedPriceUnit.denomination ==  "CENT"
    And match pricing_response.store.regular.equivalizedPriceUnit.amount ==  0.00
    And match pricing_response.store.regular.nFor.count == +upsert_price_info.regularNFor
    And match pricing_response.store.regular.nFor.price == upsert_price_info.regularPrice
    And match pricing_response.store.orderBy == ""
    And match pricing_response.store.sellBy == ""
    And match pricing_response.store.electronicArticleSurveillanceCd == upsert_price_info.easCd
    And match pricing_response.store.womenInfantChildFlg == upsert_price_info.wicFl
    And match pricing_response.store.feeLinksCd == upsert_price_info.depPluNo
    And match pricing_response.store.healthSavingAccountFlag == "N"
    And match pricing_response.store.tareWeightCd == upsert_price_info.newTareCd
    And match pricing_response.store.restrictedSaleItemCd == upsert_price_info.rstSlsCd
    And match pricing_response.store.quantityRequiredFlg == "N"
    And match pricing_response.store.priceRequiredFlg == upsert_price_info.prcReqFl
    And match pricing_response.store.inStorePriceChangeFlg == "N"
    And match pricing_response.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricing_response.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricing_response.store.upcType == "BASE"
    And match pricing_response.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricing_response.store.referenceNFor == upsert_price_info.referenceNFor
    And match pricing_response.store.referencePrice == +upsert_price_info.referencePriceAmt
    And match pricing_response.store.labelCode == upsert_price_info.labelCode
    And match pricing_response.store.twoTierEligibleFlag == upsert_price_info.twoTierEligibleFlag
    And match pricing_response.store.calculatedReferenceUnitPrice == (+upsert_price_info.referencePriceAmt/+upsert_price_info.referenceNFor)

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call(test_data_generator_path, { events: [delete_price_info] })

  @regression
  Scenario: Verify store pricing displays 'calculatedReferenceUnitPrice' for item with 2t pricing and without promo.
    * table events
      | event               | upc             | division      | store   | regularPrice  | promoPrice    | promoNFor     | maxCpnQty     | cpnNo         | referencePriceAmt | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | promoEffectiveDate                | promoExpirationDate               | twoTierEligibleFlag | itemIds                            | effDate       | transactionDate                   | giveAllPrices |
      | 'DELETE_PRICE_INFO' | '2025090200008' | '014'         | '00383' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                     | '#notpresent'       | '#notpresent'                      | '#notpresent' | '#notpresent'                     | '#notpresent' |
      | 'DELETE_PRICE_INFO' | '2025090200009' | '014'         | '00383' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                     | '#notpresent'       | '#notpresent'                      | '#notpresent' | '#notpresent'                     | '#notpresent' |
      | 'UPSERT_PRICE_INFO' | '2025090200008' | '014'         | '00383' | 11.99         | '#notpresent' | '#notpresent' | null          | '#notpresent' | '14.15'           | 'TWTR'        | 0             | null          | null          | 1             | '#notpresent'                     | '#notpresent'                     | 'Y'                 | '#notpresent'                      | '05/01/2025'  | '#notpresent'                     | '#notpresent' |
      | 'UPSERT_PRICE_INFO' | '2025090200009' | '014'         | '00383' | 9.99          | 15.50         | 2             | 99            | '46829'       | '#notpresent'     | 'PFS1'        | 1             | "Y"           | "Y"           | 0             | parser.getDate("MM/dd/yyyy", -30) | parser.getDate("MM/dd/yyyy", -20) | '#notpresent'       | '#notpresent'                      | '#notpresent' | '#notpresent'                     | '#notpresent' |
      | 'PRICING_SERVICE'   | '#notpresent'   | '#notpresent' | '00383' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                     | '#notpresent'                     | '#notpresent'       | ['2025090200008', '2025090200009'] | '#notpresent' | parser.getDate("yyyy-MM-dd", -30) | true          |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info_2t = payloads_array[0]
    * def delete_price_info_non_2t = payloads_array[1]
    * def upsert_price_info_2t = payloads_array[2]
    * def upsert_price_info_non_2t = payloads_array[3]
    * def pricing_svc_payload = payloads_array[4]

    * def upc_1 = upsert_price_info_2t.upc
    * def upc_2 = upsert_price_info_non_2t.upc
    * def division = upsert_price_info_2t.division
    * def store = upsert_price_info_2t.store
    * def effective_date_2t = parser.parseDate(upsert_price_info_2t.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_non_2t = parser.parseDate(upsert_price_info_non_2t.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date_non_2t = parser.parseDate(upsert_price_info_non_2t.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_expiration_date_non_2t = parser.parseDate(upsert_price_info_non_2t.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info_2t, delete_price_info_non_2t, upsert_price_info_2t, upsert_price_info_non_2t] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    * def pricing_response = karate.sort(pricingServiceCall.response, x => x.itemId)
    And def pricing_response_2t = pricing_response[0]
    And def pricing_response_non_2t = pricing_response[1]

    Then match pricing_response_2t.itemId == upc_1
    And match pricing_response_2t.storePrices[0].displayTemplate == "WhiteTag"
    And match pricing_response_2t.storePrices[0].location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricing_response_2t.storePrices[0].price.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date_2t
    And match pricing_response_2t.storePrices[0].price.regular.unitPrice ==  upsert_price_info_2t.regularPrice
    And match pricing_response_2t.storePrices[0].price.regular.equivalizedPriceUnit.unit ==  "PER EACH"
    And match pricing_response_2t.storePrices[0].price.regular.equivalizedPriceUnit.denomination ==  "CENT"
    And match pricing_response_2t.storePrices[0].price.regular.equivalizedPriceUnit.amount == 0.0
    And match pricing_response_2t.storePrices[0].price.regular.nFor.count == +upsert_price_info_2t.regularNFor
    And match pricing_response_2t.storePrices[0].price.regular.nFor.price == upsert_price_info_2t.regularPrice
    And match pricing_response_2t.storePrices[0].orderBy == ""
    And match pricing_response_2t.storePrices[0].sellBy == ""
    And match pricing_response_2t.storePrices[0].electronicArticleSurveillanceCd == upsert_price_info_2t.easCd
    And match pricing_response_2t.storePrices[0].womenInfantChildFlg == upsert_price_info_2t.wicFl
    And match pricing_response_2t.storePrices[0].feeLinksCd == upsert_price_info_2t.depPluNo
    And match pricing_response_2t.storePrices[0].healthSavingAccountFlag == "N"
    And match pricing_response_2t.storePrices[0].tareWeightCd == upsert_price_info_2t.newTareCd
    And match pricing_response_2t.storePrices[0].restrictedSaleItemCd == upsert_price_info_2t.rstSlsCd
    And match pricing_response_2t.storePrices[0].quantityRequiredFlg == "N"
    And match pricing_response_2t.storePrices[0].priceRequiredFlg == upsert_price_info_2t.prcReqFl
    And match pricing_response_2t.storePrices[0].inStorePriceChangeFlg == "N"
    And match pricing_response_2t.storePrices[0].source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricing_response_2t.storePrices[0].modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricing_response_2t.storePrices[0].upcType == "BASE"
    And match pricing_response_2t.storePrices[0].eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricing_response_2t.storePrices[0].referenceNFor == upsert_price_info_2t.referenceNFor
    And match pricing_response_2t.storePrices[0].referencePrice == +upsert_price_info_2t.referencePriceAmt
    And match pricing_response_2t.storePrices[0].labelCode == upsert_price_info_2t.labelCode
    And match pricing_response_2t.storePrices[0].twoTierEligibleFlag == upsert_price_info_2t.twoTierEligibleFlag
    And match pricing_response_2t.storePrices[0].calculatedReferenceUnitPrice == (+upsert_price_info_2t.referencePriceAmt/+upsert_price_info_2t.referenceNFor)

    Then match pricing_response_non_2t.itemId == upc_2
    And match pricing_response_non_2t.storePrices[0].displayTemplate == "YellowTag"
    And match pricing_response_non_2t.storePrices[0].location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricing_response_non_2t.storePrices[0].price.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date_non_2t
    And match pricing_response_non_2t.storePrices[0].price.regular.unitPrice ==  upsert_price_info_non_2t.regularPrice
    And match pricing_response_non_2t.storePrices[0].price.regular.equivalizedPriceUnit.unit ==  "PER PAIR"
    And match pricing_response_non_2t.storePrices[0].price.regular.equivalizedPriceUnit.denomination ==  "DOLLAR"
    And match pricing_response_non_2t.storePrices[0].price.regular.equivalizedPriceUnit.amount == upsert_price_info_non_2t.regularPrice
    And match pricing_response_non_2t.storePrices[0].price.regular.nFor.count == +upsert_price_info_non_2t.regularNFor
    And match pricing_response_non_2t.storePrices[0].price.regular.nFor.price == upsert_price_info_non_2t.regularPrice
    And match pricing_response_non_2t.storePrices[0].price.promo.unitPrice == upsert_price_info_non_2t.promoPrice/upsert_price_info_non_2t.promoNFor
    * def actual_promo_expiration_date = parser.parseDate(pricing_response_non_2t.storePrices[0].price.promo.expirationDate, "yyyy-MM-dd")
    And match actual_promo_expiration_date == promo_expiration_date_non_2t
    * def actual_promo_effective_date = parser.parseDate(pricing_response_non_2t.storePrices[0].price.promo.effectiveDate, "yyyy-MM-dd")
    And match actual_promo_effective_date == promo_effective_date_non_2t
    And match pricing_response_non_2t.storePrices[0].price.promo.defaultPromoDescription == "$7.75"
    And match pricing_response_non_2t.storePrices[0].price.promo.quantityLimit == upsert_price_info_non_2t.maxCpnQty
    And match pricing_response_non_2t.storePrices[0].price.promo.equivalizedPriceUnit.unit == "PER PAIR"
    And match pricing_response_non_2t.storePrices[0].price.promo.equivalizedPriceUnit.denomination == "DOLLAR"
    And match pricing_response_non_2t.storePrices[0].price.promo.equivalizedPriceUnit.amount == upsert_price_info_non_2t.promoPrice/upsert_price_info_non_2t.promoNFor
    And match pricing_response_non_2t.storePrices[0].price.promo.nFor.count == upsert_price_info_non_2t.promoNFor
    And match pricing_response_non_2t.storePrices[0].price.promo.nFor.price == upsert_price_info_non_2t.promoPrice
    And match pricing_response_non_2t.storePrices[0].price.promo.linkedOfferCode == upsert_price_info_non_2t.cpnNo
    And match pricing_response_non_2t.storePrices[0].orderBy == ""
    And match pricing_response_non_2t.storePrices[0].sellBy == ""
    And match pricing_response_non_2t.storePrices[0].electronicArticleSurveillanceCd == upsert_price_info_non_2t.easCd
    And match pricing_response_non_2t.storePrices[0].womenInfantChildFlg == upsert_price_info_non_2t.wicFl
    And match pricing_response_non_2t.storePrices[0].feeLinksCd == upsert_price_info_non_2t.depPluNo
    And match pricing_response_non_2t.storePrices[0].healthSavingAccountFlag == "N"
    And match pricing_response_non_2t.storePrices[0].tareWeightCd == upsert_price_info_non_2t.newTareCd
    And match pricing_response_non_2t.storePrices[0].restrictedSaleItemCd == upsert_price_info_non_2t.rstSlsCd
    And match pricing_response_non_2t.storePrices[0].quantityRequiredFlg == "N"
    And match pricing_response_non_2t.storePrices[0].priceRequiredFlg == upsert_price_info_non_2t.prcReqFl
    And match pricing_response_non_2t.storePrices[0].inStorePriceChangeFlg == "N"
    And match pricing_response_non_2t.storePrices[0].source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricing_response_non_2t.storePrices[0].modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricing_response_non_2t.storePrices[0].upcType == "BASE"
    And match pricing_response_non_2t.storePrices[0].eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricing_response_non_2t.storePrices[0].labelCode == upsert_price_info_non_2t.labelCode
    And match pricing_response_non_2t.storePrices[0].twoTierEligibleFlag == upsert_price_info_non_2t.twoTierEligibleFlag

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call(test_data_generator_path, { events: [delete_price_info_2t, delete_price_info_non_2t] })

  @regression
  Scenario: Verify store pricing displays calculatedReferenceUnitPrice for item with 2t pricing along with trailers
    * table events
      | event                 | upc             | division      | store         | regularPrice  | referencePriceAmt | labelCode     | untFtrAm      | referenceNFor | twoTierEligibleFlag | effDate                          | itemIds           | transactionDate              | base_item_id    | trailer_item_id |
      | 'DELETE_PRICE_INFO'   | '2025090200010' | '014'         | '00383'       | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'                    | '#notpresent'     | '#notpresent'                | '#notpresent'   | '#notpresent'   |
      | 'BASE_TRAILER_DELETE' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'                    | '#notpresent'     | '#notpresent'                | '2025090200010' | '2025090200100' |
      | 'BASE_TRAILER_INSERT' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'                    | '#notpresent'     | '#notpresent'                | '2025090200010' | '2025090200100' |
      | 'UPSERT_PRICE_INFO'   | '2025090200010' | '014'         | '00383'       | 11.99         | '14.15'           | 'TWTR'        | 0             | 1             | 'Y'                 | parser.getDate("MM/dd/yyyy", -1) | '#notpresent'     | '#notpresent'                | '#notpresent'   | '#notpresent'   |
      | 'PRICING_SERVICE'     | '#notpresent'   | '#notpresent' | '00383'       | '#notpresent' | '#notpresent'     | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'       | '#notpresent'                    | ['2025090200100'] | parser.getDate("yyyy-MM-dd") | '#notpresent'   | '#notpresent'   |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_price_info = payloads_array[0]
    * def base_trailer_delete = payloads_array[1]
    * def base_trailer_insert = payloads_array[2]
    * def upsert_price_info = payloads_array[3]
    * def pricing_svc_payload = payloads_array[4]

    * def upc = upsert_price_info.upc
    * def trailer_id = base_trailer_insert.trailer_item_id
    * def division = upsert_price_info.division
    * def store = upsert_price_info.store
    * def effective_date = parser.parseDate(upsert_price_info.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_price_info, base_trailer_delete, base_trailer_insert, upsert_price_info] })

    #Get facility id
    * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricing_response = karate.sort(pricingServiceCall.response, x => x.itemId)[0]

    Then match pricing_response.itemId == trailer_id
    And match pricing_response.store.displayTemplate == "WhiteTag"
    And match pricing_response.store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricing_response.store.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricing_response.store.regular.unitPrice ==  upsert_price_info.regularPrice
    And match pricing_response.store.regular.equivalizedPriceUnit.unit ==  "PER EACH"
    And match pricing_response.store.regular.equivalizedPriceUnit.denomination ==  "CENT"
    And match pricing_response.store.regular.equivalizedPriceUnit.amount ==  0.00
    And match pricing_response.store.regular.nFor.count == +upsert_price_info.regularNFor
    And match pricing_response.store.regular.nFor.price == upsert_price_info.regularPrice
    And match pricing_response.store.orderBy == ""
    And match pricing_response.store.sellBy == ""
    And match pricing_response.store.electronicArticleSurveillanceCd == upsert_price_info.easCd
    And match pricing_response.store.womenInfantChildFlg == upsert_price_info.wicFl
    And match pricing_response.store.feeLinksCd == upsert_price_info.depPluNo
    And match pricing_response.store.healthSavingAccountFlag == "N"
    And match pricing_response.store.tareWeightCd == upsert_price_info.newTareCd
    And match pricing_response.store.restrictedSaleItemCd == upsert_price_info.rstSlsCd
    And match pricing_response.store.quantityRequiredFlg == "N"
    And match pricing_response.store.priceRequiredFlg == upsert_price_info.prcReqFl
    And match pricing_response.store.inStorePriceChangeFlg == "N"
    And match pricing_response.store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricing_response.store.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricing_response.store.upcType == "TRAILER"
    And match pricing_response.store.eventType == "STORE_PRICE_UPDATE_EVENT"
    And match pricing_response.store.referenceNFor == upsert_price_info.referenceNFor
    And match pricing_response.store.referencePrice == +upsert_price_info.referencePriceAmt
    And match pricing_response.store.labelCode == upsert_price_info.labelCode
    And match pricing_response.store.twoTierEligibleFlag == upsert_price_info.twoTierEligibleFlag
    And match pricing_response.store.calculatedReferenceUnitPrice == (+upsert_price_info.referencePriceAmt/+upsert_price_info.referenceNFor)

    #Cleaning out the existing data from store_price, item_attributes and one_ppc_local_price_linked_offer_details_lkp tables
    * karate.call(test_data_generator_path, { events: [delete_price_info] })
