Feature: Pricing Service (Azure) Automated smoke1 test suite
  Background:
    * configure ssl = true
    * def cassandra_utility = Java.type('com.krogerqa.oneppc.utils.CassandraUtility')
    * def cassandra_session = cassandra_utility.getCassandraSession( cassandra_db_host, 9042, cassandra_db_name,  cassandra_db_user,  cassandra_db_password )
    * def Json_Assert = Java.type('com.krogerqa.karatecentral.utilities.jsonXAssert')
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')


  @smoke1 @regression @pricing
  Scenario: Validate Pricing service returns the correct information from a POSH regular price for the following properties "Price", "regularNFor", "orderBy", "sellBy".
    #Read and mock the test payload
    * def upc = "0019235703709"
    * def new_price = 22.95
    * def reg_expected_description = '$' + new_price.toString()
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.upc = upc
    * set upsert_price_info_payload.labelCode = 'R018'
    * set upsert_price_info_payload.regularPrice = new_price
    * set upsert_price_info_payload.untFtrAm = 0
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.untOvdCd = null
    * set upsert_price_info_payload.easCd = null
    * set upsert_price_info_payload.referenceNFor = 5

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info.feature', upsert_price_info_payload)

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

    #Read and mock the test payload for Pricing Service
    * def pricing_service_payload = read('classpath:/com/krogerqa/oneppc/data/pricing_service.json')
    * set pricing_service_payload.filter.itemIds[0] = upc
    * set pricing_service_payload.filter.division = division
    * set pricing_service_payload.filter.store = store

    #Produce pricing service call and store Pricing Service response in a variable
    * def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') pricing_service_payload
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
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info.feature', {"upc": upc, "division": division, "store": store})

  @smoke1 @regression @pricing
  Scenario: Validate Pricing service returns the correct information from a POSH price with promo for the following properties "Price", "regularNFor", "orderBy", "sellBy".
    #Read and mock the test payload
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

    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.upc = upc
    * set upsert_price_info_payload.regularPrice = new_price
    * set upsert_price_info_payload.promoPrice = promoPrice
    * set upsert_price_info_payload.promoNFor = promoNFor
    * set upsert_price_info_payload.promoEffectiveDate = promoEffective
    * set upsert_price_info_payload.promoExpirationDate = promoExpiration
    * set upsert_price_info_payload.maxCpnQty = maxCpn
    * set upsert_price_info_payload.cpnNo = cpnNo
    * set upsert_price_info_payload.untFtrAm = 1
    * set upsert_price_info_payload.untPrcSizeCd = "Y"
    * set upsert_price_info_payload.untOvdCd = "Y"
    * set upsert_price_info_payload.easCd = null

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info.feature', upsert_price_info_payload)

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

    #Read and mock the test payload for Pricing Service
    * def pricing_service_payload = read('classpath:/com/krogerqa/oneppc/data/pricing_service.json')
    * set pricing_service_payload.filter.itemIds[0] = upc
    * set pricing_service_payload.filter.division = division
    * set pricing_service_payload.filter.store = store

    #Produce pricing service call and store Pricing Service response in a variable
    * def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') pricing_service_payload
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
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info.feature', {"upc": upc, "division": division, "store": store})

  @smoke1 @regression @pricing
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

    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.upc = upc
    * set upsert_price_info_payload.regularPrice = new_price
    * set upsert_price_info_payload.promoPrice = promoPrice
    * set upsert_price_info_payload.promoNFor = promoNFor
    * set upsert_price_info_payload.promoEffectiveDate = promoEffective
    * set upsert_price_info_payload.promoExpirationDate = promoExpiration
    * set upsert_price_info_payload.maxCpnQty = maxCpn
    * set upsert_price_info_payload.cpnNo = cpnNo
    * set upsert_price_info_payload.untFtrAm = 0
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.untOvdCd = null
    * set upsert_price_info_payload.easCd = null

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info.feature', upsert_price_info_payload)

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

    # Setting up the SECOND test-payload
    * def second_upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set second_upsert_price_info_payload.upc = upc
    * set second_upsert_price_info_payload.effDate = secondRegEffectiveDate
    * set second_upsert_price_info_payload.regularPrice = secondPrice
    * set second_upsert_price_info_payload.promoPrice = secondPromoPrice
    * set second_upsert_price_info_payload.promoNFor = secondPromoNFor
    * set second_upsert_price_info_payload.promoEffectiveDate = secondPromoEffective
    * set second_upsert_price_info_payload.promoExpirationDate = secondPromoExpiration
    * set second_upsert_price_info_payload.maxCpnQty = secondMaxCpn
    * set second_upsert_price_info_payload.cpnNo = secondCpnNo
    * set second_upsert_price_info_payload.untFtrAm = 0
    * set second_upsert_price_info_payload.untPrcSizeCd = null
    * set second_upsert_price_info_payload.untOvdCd = null
    * set second_upsert_price_info_payload.easCd = null

    * def second_effective_date = parser.parseDate(second_upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def second_promo_effective_date = parser.parseDate(second_upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def second_expiration_date = parser.parseDate(second_upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Produce upsert_price_info in desp
    * karate.call('classpath:com/krogerqa/oneppc/posh/features/upsert-price-info.feature', second_upsert_price_info_payload)

    #Read and mock the test payload for Pricing Service
    * def pricing_service_payload = read('classpath:/com/krogerqa/oneppc/data/pricing_service.json')
    * set pricing_service_payload.filter.giveAllPrices = true
    * set pricing_service_payload.filter.itemIds[0] = upc
    * set pricing_service_payload.filter.division = division
    * set pricing_service_payload.filter.store = store

    #Produce pricing service call and store Pricing Service response in a variable
    * def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') pricing_service_payload
    * def pricingServiceResponse = pricingServiceCall.response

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
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info.feature', {"upc": upc, "division": division, "store": store})

  @smoke1 @regression @pricing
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

    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.upc = upc
    * set upsert_price_info_payload.regularPrice = new_price
    * set upsert_price_info_payload.promoPrice = promoPrice
    * set upsert_price_info_payload.promoNFor = promoNFor
    * set upsert_price_info_payload.promoEffectiveDate = promoEffective
    * set upsert_price_info_payload.promoExpirationDate = promoExpiration
    * set upsert_price_info_payload.maxCpnQty = maxCpn
    * set upsert_price_info_payload.cpnNo = cpnNo
    * set upsert_price_info_payload.untFtrAm = 0
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.untOvdCd = null
    * set upsert_price_info_payload.easCd = null

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info.feature', upsert_price_info_payload)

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

    # Setting up the SECOND test-payload
    * def second_upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set second_upsert_price_info_payload.upc = upc
    * set second_upsert_price_info_payload.effDate = secondRegEffectiveDate
    * set second_upsert_price_info_payload.regularPrice = secondPrice
    * set second_upsert_price_info_payload.promoPrice = secondPromoPrice
    * set second_upsert_price_info_payload.promoNFor = secondPromoNFor
    * set second_upsert_price_info_payload.promoEffectiveDate = secondPromoEffective
    * set second_upsert_price_info_payload.promoExpirationDate = secondPromoExpiration
    * set second_upsert_price_info_payload.maxCpnQty = secondMaxCpn
    * set second_upsert_price_info_payload.cpnNo = secondCpnNo
    * set second_upsert_price_info_payload.untFtrAm = 0
    * set second_upsert_price_info_payload.untPrcSizeCd = null
    * set second_upsert_price_info_payload.untOvdCd = null
    * set second_upsert_price_info_payload.easCd = null

    #Produce upsert_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info.feature', second_upsert_price_info_payload)

    #Read and mock the test payload for Pricing Service
    * def pricing_service_payload = read('classpath:/com/krogerqa/oneppc/data/pricing_service.json')
    * set pricing_service_payload.filter.giveAllPrices = false
    * set pricing_service_payload.filter.itemIds[0] = upc
    * set pricing_service_payload.filter.division = division
    * set pricing_service_payload.filter.store = store

    #Produce pricing service call and store Pricing Service response in a variable
    * def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') pricing_service_payload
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
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info.feature', {"upc": upc, "division": division, "store": store})

  @smoke1 @regression @pricing
  Scenario: Validate Pricing service returns a future regular price if we send a transaction date in the future.
    #Read and mock the test payload
    * def upc = "0019235703715"
    * def new_price = 99.99
    * def regular_effective_date = "12/01/2025"
    * def transaction_date = "2025-12-02"

    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.upc = upc
    * set upsert_price_info_payload.effDate = regular_effective_date
    * set upsert_price_info_payload.regularPrice = new_price
    * set upsert_price_info_payload.untFtrAm = 0
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.untOvdCd = null
    * set upsert_price_info_payload.easCd = null

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info.feature', upsert_price_info_payload)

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

    #Read and mock the test payload for Pricing Service
    * def pricing_service_payload = read('classpath:/com/krogerqa/oneppc/data/pricing_service.json')
    * set pricing_service_payload.filter.transactionDate = transaction_date
    * set pricing_service_payload.filter.itemIds[0] = upc
    * set pricing_service_payload.filter.division = division
    * set pricing_service_payload.filter.store = store

    #Produce pricing service call and store Pricing Service response in a variable
    * def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') pricing_service_payload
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
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info.feature', {"upc": upc, "division": division, "store": store})

  @smoke1 @regression @pricing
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

    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.upc = upc
    * set upsert_price_info_payload.effDate = regular_effective_date
    * set upsert_price_info_payload.regularPrice = new_price
    * set upsert_price_info_payload.promoPrice = promoPrice
    * set upsert_price_info_payload.promoNFor = promoNFor
    * set upsert_price_info_payload.promoEffectiveDate = promoEffective
    * set upsert_price_info_payload.promoExpirationDate = promoExpiration
    * set upsert_price_info_payload.maxCpnQty = maxCpn
    * set upsert_price_info_payload.cpnNo = cpnNo
    * set upsert_price_info_payload.untFtrAm = 0
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.untOvdCd = null
    * set upsert_price_info_payload.easCd = null

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info.feature', upsert_price_info_payload)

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

    #Read and mock the test payload for Pricing Service
    * def pricing_service_payload = read('classpath:/com/krogerqa/oneppc/data/pricing_service.json')
    * set pricing_service_payload.filter.itemIds[0] = upc
    * set pricing_service_payload.filter.division = division
    * set pricing_service_payload.filter.store = store
    * set pricing_service_payload.filter.transactionDate = transaction_date

    #Produce pricing service call and store Pricing Service response in a variable
    * def pricingServiceCall = call read('classpath:/com/krogerqa/oneppc/pricing/features/pricing-service-call.feature') pricing_service_payload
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
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info.feature', {"upc": upc, "division": division, "store": store})