Feature: SPA Consumer API smoke test

Background:
  * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
  * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

@smoke @regression @spaAPI_Positive
Scenario: Validate SPA Consumer create-update-restore flow

  * table events
      | event                      | action    | couponCode | promoCode | couponRequiredQuantity | deptCode | deptName   | divisionNumber | storeNumber | inStoreChangeFlag | isBaseUpc | itemDescription     | operatorId | orderBy | priceMvp | priceRegular | quantity | sellBy | priceRequired | quantityAllowed | quantityRequired | wic | weightPriceRequired | restrictedSale | trailerUpcs | upcs            | baseUpc         |
      | 'SPA_API_CONSUMER_CREATE'  | 'add'     | ''         | ''        | ''                     | '30'     | 'SUPPLIES' | '014'          | '00383'     | 'N'               | true      | 'STAGED CPAY PYMNT' | 'dou7146'  | 'unit'  | '0'      | '9.99'       | '1'      | 'Unit' | 'N'           | 'N'             | 'N'              | 'N' | 'N'                 | '01'           | []          | '9999999920096' | '9999999920096' |
      | 'SPA_API_CONSUMER_UPDATE'  | 'update'  | ''         | ''        | ''                     | '30'     | 'SUPPLIES' | '014'          | '00383'     | 'N'               | true      | 'STAGED CPAY PYMNT' | 'dou7146'  | 'unit'  | '0'      | '8.99'       | '1'      | 'Unit' | 'N'           | 'N'             | 'N'              | 'N' | 'N'                 | '01'           | []          | '9999999920096' | '9999999920096' |
      | 'SPA_API_CONSUMER_RESTORE' | 'restore' | ''         | ''        | ''                     | '30'     | 'SUPPLIES' | '014'          | '00383'     | 'N'               | true      | 'STAGED CPAY PYMNT' | 'dou7146'  | 'unit'  | '0'      | '9.99'       | '1'      | 'Unit' | 'N'           | 'N'             | 'N'              | 'N' | 'N'                 | '01'           | []          | '9999999920096' | '9999999920096' |

  * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads
  * def createPayload = payloads_array[0]
  * def updatePayload = payloads_array[1]
  * def restorePayload = payloads_array[2]

  # Define Create SPA API data
  * def division = createPayload.divisionNumber
  * def store = createPayload.storeNumber
  * def upc = createPayload.baseUpc
  * def effective_date = parser.getDate("yyyy-MM-dd", "UTC")
  * def effective_date_tmp = effective_date + "T00:00:00Z"

  # Get facility id
  * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', { "division": division, "store": store }).facility_id

  # Clean existing data
  * karate.call(cassandra_path + '@delete_store_prices', { "facility_id": facility_id, "item_id": upc })

  # Call SPA Consumer Create API
  * def result = karate.call(spa_feature_path + 'spa_consumer_call.feature', createPayload)
  Then match result.statusCode == 200
  And match result.responseData.responseStatus == 'OK'
  And match result.responseData.responseMessage == 'Successfully processed the SPA data for base UPC: ' + createPayload.baseUpc + ' with price: ' + createPayload.priceRegular + ' and quantity: ' + createPayload.quantity


  # # Validate store_prices record in table after Create SPA API request
  * def store_prices_list = karate.call(cassandra_path + '@select_store_prices_wo_filter', { facility_id: facility_id, item_id: upc, effective_date: effective_date_tmp }).store_prices_list
  * match store_prices_list != []
  * def store_prices_row = get[0] store_prices_list
  Then match store_prices_row.item_id == upc
  * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd")
  And match actual_effective_date == effective_date
  And match store_prices_row.epc_display_template_txt == "WhiteTag"
  * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
  And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
  And match store_prices_row.facility_id == facility_id
  And match store_prices_row.coupon_type_cd == "null"
  And match store_prices_row.regular_nfor_cnt == parseInt(createPayload.quantity)
  And match store_prices_row.epc_regular_price_amt == parseFloat(createPayload.priceRegular)
  And match store_prices_row.regular_price_amt == parseFloat(createPayload.priceRegular)
  And match store_prices_row.event_type_cd == "SPA_EPC_NETVALUE_CREATE"
  And match store_prices_row.source_cd == "ngpp-ppcrealtimeprice"

  # Get Desp Kafka message and Validate DESP Kafka message
  And json message = karate.call(desp_consumer_path + '@get_message', { arg: [upc, division, store, "SPA_EPC_NETVALUE_CREATE"] }).message
  Then karate.call(desp_consumer_path + '@validate_upsert_price_info', { "desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": "SPA_EPC_NETVALUE_CREATE" })

  ## UPDATE SPA API
  # Define Update SPA API data
  * def division = updatePayload.divisionNumber
  * def store = updatePayload.storeNumber
  * def upc = updatePayload.baseUpc
  * def effective_date = parser.getDate("yyyy-MM-dd", "UTC")
  * def effective_date_tmp = effective_date + "T00:00:00Z"

  # Get facility id
  * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', { "division": division, "store": store }).facility_id

  # Call SPA Consumer Update API
  * def result = karate.call(spa_feature_path + 'spa_consumer_call.feature', updatePayload)
  Then match result.statusCode == 200
  And match result.responseData.responseStatus == 'OK'
  And match result.responseData.responseMessage == 'Successfully processed the SPA data for base UPC: ' + updatePayload.baseUpc + ' with price: ' + updatePayload.priceRegular + ' and quantity: ' + updatePayload.quantity

  # Validate store_prices record in table after Update SPA API request
  * def store_prices_list = karate.call(cassandra_path + '@select_store_prices_wo_filter', { facility_id: facility_id, item_id: upc, effective_date: effective_date_tmp }).store_prices_list
  * match store_prices_list != []
  * def store_prices_row = get[0] store_prices_list
  Then match store_prices_row.item_id == upc
  * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd")
  And match actual_effective_date == effective_date
  And match store_prices_row.epc_display_template_txt == "WhiteTag"
  * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
  And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
  And match store_prices_row.facility_id == facility_id
  And match store_prices_row.coupon_type_cd == "null"
  And match store_prices_row.regular_nfor_cnt == parseInt(updatePayload.quantity)
  And match store_prices_row.epc_regular_price_amt == parseFloat(updatePayload.priceRegular)
  And match store_prices_row.regular_price_amt == parseFloat(createPayload.priceRegular)
  And match store_prices_row.event_type_cd == "SPA_EPC_NETVALUE_MODIFY"
  And match store_prices_row.source_cd == "ngpp-ppcrealtimeprice"

  # Get Desp Kafka message and Validate DESP Kafka message after Update SPA API
  And json message = karate.call(desp_consumer_path + '@get_message', { arg: [upc, division, store, "SPA_EPC_NETVALUE_MODIFY"] }).message
  Then karate.call(desp_consumer_path + '@validate_upsert_price_info', { "desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": "SPA_EPC_NETVALUE_MODIFY" })

  ## RESTORE SPA API
  # Define Restore SPA API data
  * def division = restorePayload.divisionNumber
  * def store = restorePayload.storeNumber
  * def upc = restorePayload.baseUpc
  * def effective_date = parser.getDate("yyyy-MM-dd", "UTC")
  * def effective_date_tmp = effective_date + "T00:00:00Z"

  # Get facility id
  * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', { "division": division, "store": store }).facility_id

  # Call SPA Consumer Restore API
  * def result = karate.call(spa_feature_path + 'spa_consumer_call.feature', { requestBody: restorePayload, expectedStatus: 200 })
  Then match result.statusCode == 200
  And match result.responseData.responseStatus == 'OK'
  And match result.responseData.responseMessage == 'Successfully processed the SPA data for base UPC: ' + restorePayload.baseUpc + ' with price: ' + restorePayload.priceRegular + ' and quantity: ' + restorePayload.quantity

  # Validate store_prices record in table after Restore SPA API request
  * def store_prices_list = karate.call(cassandra_path + '@select_store_prices_wo_filter', { facility_id: facility_id, item_id: upc, effective_date: effective_date_tmp }).store_prices_list
  * match store_prices_list != []
  * def store_prices_row = get[0] store_prices_list
  Then match store_prices_row.item_id == upc
  * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd")
  And match actual_effective_date == effective_date
  And match store_prices_row.epc_display_template_txt == "null"
  * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
  And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
  And match store_prices_row.facility_id == facility_id
  And match store_prices_row.coupon_type_cd == "null"
  And match store_prices_row.regular_nfor_cnt == parseInt(restorePayload.quantity)
  And match store_prices_row.epc_regular_price_amt == "null"
  And match store_prices_row.regular_price_amt == parseFloat(restorePayload.priceRegular)
  And match store_prices_row.event_type_cd == "SPA_EPC_NETVALUE_RESTORE"
  And match store_prices_row.source_cd == "ngpp-ppcrealtimeprice"

  # Get Desp Kafka message and Validate DESP Kafka message after Restore SPA API
  And json message = karate.call(desp_consumer_path + '@get_message', { arg: [upc, division, store, "SPA_EPC_NETVALUE_RESTORE"] }).message
  Then karate.call(desp_consumer_path + '@validate_upsert_price_info', { "desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": "SPA_EPC_NETVALUE_RESTORE" })

  # Deleting Store Price Item Entry
  * karate.call(cassandra_path + '@delete_store_prices', { "facility_id": facility_id, "item_id": upc })


@smoke @regression
Scenario: Validate SPA Consumer negative restore flow with insert regular

  * table events
    | event                      | action    | couponCode | promoCode | couponRequiredQuantity | deptCode | deptName   | divisionNumber | storeNumber | inStoreChangeFlag | isBaseUpc | itemDescription     | operatorId | orderBy | priceMvp | priceRegular | quantity | sellBy | priceRequired | quantityAllowed | quantityRequired | wic | weightPriceRequired | restrictedSale | trailerUpcs | upcs            | baseUpc         | itemId          | division | store   | regularPrice | regularNFor |
    | 'SPA_API_CONSUMER_CREATE'  | 'add'     | ''         | ''        | ''                     | '30'     | 'SUPPLIES' | '014'          | '00383'     | 'N'               | true      | 'STAGED CPAY PYMNT' | 'dou7146'  | 'unit'  | '0'      | '9.99'       | '1'      | 'Unit' | 'N'           | 'N'             | 'N'              | 'N' | 'N'                 | '01'           | []          | '9999999920097' | '9999999920097' | ''              | ''       | ''      | ''           | ''          |
    | 'SPA_API_CONSUMER_UPDATE'  | 'update'  | ''         | ''        | ''                     | '30'     | 'SUPPLIES' | '014'          | '00383'     | 'N'               | true      | 'STAGED CPAY PYMNT' | 'dou7146'  | 'unit'  | '0'      | '8.99'       | '1'      | 'Unit' | 'N'           | 'N'             | 'N'              | 'N' | 'N'                 | '01'           | []          | '9999999920097' | '9999999920097' | ''              | ''       | ''      | ''           | ''          |
    | 'SPA_API_CONSUMER_RESTORE' | 'restore' | ''         | ''        | ''                     | '30'     | 'SUPPLIES' | '014'          | '00383'     | 'N'               | true      | 'STAGED CPAY PYMNT' | 'dou7146'  | 'unit'  | '0'      | '9.99'       | '1'      | 'Unit' | 'N'           | 'N'             | 'N'              | 'N' | 'N'                 | '01'           | []          | '9999999920097' | '9999999920097' | ''              | ''       | ''      | ''           | ''          |
    | 'INSERT_REGULAR'           | ''        | ''         | ''        | ''                     | ''       | ''         | ''             | ''          | ''                | ''        | ''                  | ''         | ''      | ''       | ''           | ''       | ''     | ''            | ''              | ''               | ''  | ''                  | ''             | []          | ''              | ''              | '9999999920097' | '014'    | '00383' | 13.99        | 1           |

  * def spaEvents = karate.filter(events, function(x){ return x.event != 'INSERT_REGULAR' })
  * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: spaEvents } }).final_payloads
  * def createPayload = payloads_array[0]
  * def updatePayload = payloads_array[1]
  * def restorePayload = payloads_array[2]

  * def regularRow = karate.filter(events, function(x){ return x.event == 'INSERT_REGULAR' })[0]
  * def insertRegularPayload = {}
  * set insertRegularPayload.emergencyPriceChanges = []
  * def epcItem = {}
  * set epcItem.itemId = regularRow.itemId
  * set epcItem.division = regularRow.division
  * set epcItem.store = regularRow.store
  * set epcItem.regularPrice = regularRow.regularPrice
  * set epcItem.regularNFor = regularRow.regularNFor
  * set epcItem.promoPrice = null
  * set epcItem.promoNFor = null
  * set epcItem.promoExpirationDate = null
  * set epcItem.linkedOffer = null
  * set epcItem.timestamp = '2025-09-25T19:55:48.234Z'
  * set epcItem.eventType = 'INSERT_REGULAR'
  * set epcItem.centsOffAmount = null
  * set epcItem.percentOffItems = null
  * set insertRegularPayload.emergencyPriceChanges[0] = epcItem

  # Define Create SPA API data
  * def division = createPayload.divisionNumber
  * def store = createPayload.storeNumber
  * def upc = createPayload.baseUpc
  * def effective_date = parser.getDate("yyyy-MM-dd", "UTC")
  * def effective_date_tmp = effective_date + "T00:00:00Z"

  # Get facility id
  * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', { "division": division, "store": store }).facility_id

  # Clean existing data
  * karate.call(cassandra_path + '@delete_store_prices', { "facility_id": facility_id, "item_id": upc })

  # Call SPA Consumer Create API
  * def result = karate.call(spa_feature_path + 'spa_consumer_call.feature', createPayload)
  Then match result.statusCode == 200
  And match result.responseData.responseStatus == 'OK'
  And match result.responseData.responseMessage == 'Successfully processed the SPA data for base UPC: ' + createPayload.baseUpc + ' with price: ' + createPayload.priceRegular + ' and quantity: ' + createPayload.quantity

  # Validate store_prices record in table after Create SPA API request
  * def store_prices_list = karate.call(cassandra_path + '@select_store_prices_wo_filter', { facility_id: facility_id, item_id: upc, effective_date: effective_date_tmp }).store_prices_list
  * match store_prices_list != []
  * def store_prices_row = get[0] store_prices_list
  Then match store_prices_row.item_id == upc
  * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd")
  And match actual_effective_date == effective_date
  And match store_prices_row.epc_display_template_txt == "WhiteTag"
  * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
  And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
  And match store_prices_row.facility_id == facility_id
  And match store_prices_row.coupon_type_cd == "null"
  And match store_prices_row.regular_nfor_cnt == parseInt(createPayload.quantity)
  And match store_prices_row.epc_regular_price_amt == parseFloat(createPayload.priceRegular)
  And match store_prices_row.regular_price_amt == parseFloat(createPayload.priceRegular)
  And match store_prices_row.event_type_cd == "SPA_EPC_NETVALUE_CREATE"
  And match store_prices_row.source_cd == "ngpp-ppcrealtimeprice"

  # Get Desp Kafka message and Validate DESP Kafka message
  And json message = karate.call(desp_consumer_path + '@get_message', { arg: [upc, division, store, "SPA_EPC_NETVALUE_CREATE"] }).message
  Then karate.call(desp_consumer_path + '@validate_upsert_price_info', { "desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": "SPA_EPC_NETVALUE_CREATE" })

  ## UPDATE SPA API
  # Define Update SPA API data
  * def division = updatePayload.divisionNumber
  * def store = updatePayload.storeNumber
  * def upc = updatePayload.baseUpc
  * def effective_date = parser.getDate("yyyy-MM-dd", "UTC")
  * def effective_date_tmp = effective_date + "T00:00:00Z"

  # Get facility id
  * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', { "division": division, "store": store }).facility_id

  # Call SPA Consumer Update API
  * def result = karate.call(spa_feature_path + 'spa_consumer_call.feature', updatePayload)
  Then match result.statusCode == 200
  And match result.responseData.responseStatus == 'OK'
  And match result.responseData.responseMessage == 'Successfully processed the SPA data for base UPC: ' + updatePayload.baseUpc + ' with price: ' + updatePayload.priceRegular + ' and quantity: ' + updatePayload.quantity

  # Validate store_prices record in table after Update SPA API request
  * def store_prices_list = karate.call(cassandra_path + '@select_store_prices_wo_filter', { facility_id: facility_id, item_id: upc, effective_date: effective_date_tmp }).store_prices_list
  * match store_prices_list != []
  * def store_prices_row = get[0] store_prices_list
  Then match store_prices_row.item_id == upc
  * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd")
  And match actual_effective_date == effective_date
  And match store_prices_row.epc_display_template_txt == "WhiteTag"
  * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
  And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
  And match store_prices_row.facility_id == facility_id
  And match store_prices_row.coupon_type_cd == "null"
  And match store_prices_row.regular_nfor_cnt == parseInt(updatePayload.quantity)
  And match store_prices_row.epc_regular_price_amt == parseFloat(updatePayload.priceRegular)
  And match store_prices_row.regular_price_amt == parseFloat(createPayload.priceRegular)
  And match store_prices_row.event_type_cd == "SPA_EPC_NETVALUE_MODIFY"
  And match store_prices_row.source_cd == "ngpp-ppcrealtimeprice"

  # Get Desp Kafka message and Validate DESP Kafka message after Update SPA API
  And json message = karate.call(desp_consumer_path + '@get_message', { arg: [upc, division, store, "SPA_EPC_NETVALUE_MODIFY"] }).message
  Then karate.call(desp_consumer_path + '@validate_upsert_price_info', { "desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": "SPA_EPC_NETVALUE_MODIFY" })

  ## Insert Regular Promo
  * karate.call(test_data_generator_path, { events: [insertRegularPayload] })

  ## RESTORE SPA API
  # Define Restore SPA API data
  * def division = restorePayload.divisionNumber
  * def store = restorePayload.storeNumber
  * def upc = restorePayload.baseUpc
  * def effective_date = parser.getDate("yyyy-MM-dd", "UTC")
  * def effective_date_tmp = effective_date + "T00:00:00Z"

  # Get facility id
  * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', { "division": division, "store": store }).facility_id

  # Call SPA Consumer Restore API
  * def result = karate.call(spa_feature_path + 'spa_consumer_call.feature', { requestBody: restorePayload, expectedStatus: 400 })
  Then match result.statusCode == 400
  And match result.responseData.responseStatus == 'BAD_REQUEST'
  And match result.responseData.responseMessage == 'Error Code: 2039 - SPA_RESTORE_CANNOT_BE_APPLIED_DUE_TO_NON_SPA_MODIFIED_RECORD'

  # Validate store_prices record in table after Restore SPA API request
  * def store_prices_list = karate.call(cassandra_path + '@select_store_prices_wo_filter', { facility_id: facility_id, item_id: upc, effective_date: effective_date_tmp }).store_prices_list
  * match store_prices_list != []
  * def store_prices_row = get[0] store_prices_list
  Then match store_prices_row.item_id == upc
  * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd")
  And match actual_effective_date == effective_date
  And match store_prices_row.epc_display_template_txt == "WhiteTag"
  * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
  And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
  And match store_prices_row.facility_id == facility_id
  And match store_prices_row.coupon_type_cd == "null"
  And match store_prices_row.regular_nfor_cnt == parseInt(insertRegularPayload.emergencyPriceChanges[0].regularNFor)
  And match store_prices_row.epc_regular_price_amt == parseFloat(insertRegularPayload.emergencyPriceChanges[0].regularPrice)
  And match store_prices_row.regular_price_amt == parseFloat(createPayload.priceRegular)
  And match store_prices_row.event_type_cd == "INSERT_REGULAR"
  And match store_prices_row.source_cd == "ngpp-ppcrealtimeprice"

  # Deleting Store Price Item Entry
  * karate.call(cassandra_path + '@delete_store_prices', { "facility_id": facility_id, "item_id": upc })

@smoke @regression @spaAPI_Negative_Promo
Scenario: Validate SPA Consumer negative restore flow with insert promo

  * table events
     | event                      | action    | couponCode | promoCode | couponRequiredQuantity | deptCode | deptName   | divisionNumber | storeNumber | inStoreChangeFlag | isBaseUpc | itemDescription     | operatorId | orderBy | priceMvp | priceRegular | quantity | sellBy | priceRequired | quantityAllowed | quantityRequired | wic | weightPriceRequired | restrictedSale | trailerUpcs | upcs            | baseUpc         | itemId          | division | store   | promoExpirationDate | linkedOffer | promoNFor | promoPrice |
     | 'SPA_API_CONSUMER_CREATE'  | 'add'     | ''         | ''        | ''                     | '30'     | 'SUPPLIES' | '014'          | '00383'     | 'N'               | true      | 'STAGED CPAY PYMNT' | 'dou7146'  | 'unit'  | '0'      | '9.99'       | '1'      | 'Unit' | 'N'           | 'N'             | 'N'              | 'N' | 'N'                 | '01'           | []          | '9999999920098' | '9999999920098' | ''              | ''       | ''      | ''                  | ''          | ''       | ''         |
     | 'SPA_API_CONSUMER_UPDATE'  | 'update'  | ''         | ''        | ''                     | '30'     | 'SUPPLIES' | '014'          | '00383'     | 'N'               | true      | 'STAGED CPAY PYMNT' | 'dou7146'  | 'unit'  | '0'      | '8.99'       | '1'      | 'Unit' | 'N'           | 'N'             | 'N'              | 'N' | 'N'                 | '01'           | []          | '9999999920098' | '9999999920098' | ''              | ''       | ''      | ''                  | ''          | ''       | ''         |
     | 'SPA_API_CONSUMER_RESTORE' | 'restore' | ''         | ''        | ''                     | '30'     | 'SUPPLIES' | '014'          | '00383'     | 'N'               | true      | 'STAGED CPAY PYMNT' | 'dou7146'  | 'unit'  | '0'      | '9.99'       | '1'      | 'Unit' | 'N'           | 'N'             | 'N'              | 'N' | 'N'                 | '01'           | []          | '9999999920098' | '9999999920098' | ''              | ''       | ''      | ''                  | ''          | ''       | ''         |
     | 'INSERT_PROMO'             | ''        | ''         | ''        | ''                     | ''       | ''         | ''             | ''          | ''                | ''        | ''                  | ''         | ''      | ''       | ''           | ''       | ''     | ''            | ''              | ''               | ''  | ''                  | ''             | []          | ''              | ''              | '9999999920098' | '014'    | '00383' | '2025-12-31'        | '17208'     | 1        | 4          |

  * def spaEvents = karate.filter(events, function(x){ return x.event != 'INSERT_PROMO' })
  * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: spaEvents } }).final_payloads
  * def createPayload = payloads_array[0]
  * def updatePayload = payloads_array[1]
  * def restorePayload = payloads_array[2]

  * def promoRow = karate.filter(events, function(x){ return x.event == 'INSERT_PROMO' })[0]
  * def insertPromoPayload = {}
  * set insertPromoPayload.emergencyPriceChanges = []
  * def epcItem = {}
  * set epcItem.itemId = promoRow.itemId
  * set epcItem.division = promoRow.division
  * set epcItem.store = promoRow.store
  * set epcItem.promoExpirationDate = promoRow.promoExpirationDate
  * set epcItem.linkedOffer = promoRow.linkedOffer
  * set epcItem.promoNFor = promoRow.promoNFor
  * set epcItem.promoPrice = promoRow.promoPrice
  * set epcItem.regularPrice = null
  * set epcItem.regularNFor = null
  * set epcItem.timestamp = '2025-09-25T19:55:48.234Z'
  * set epcItem.eventType = 'INSERT_PROMO'
  * set epcItem.centsOffAmount = null
  * set epcItem.percentOffItems = null
  * set insertPromoPayload.emergencyPriceChanges[0] = epcItem

  # Define Create SPA API data
  * def division = createPayload.divisionNumber
  * def store = createPayload.storeNumber
  * def upc = createPayload.baseUpc
  * def effective_date = parser.getDate("yyyy-MM-dd", "UTC")
  * def effective_date_tmp = effective_date + "T00:00:00Z"

  # Get facility id
  * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', { "division": division, "store": store }).facility_id

  # Clean existing data
  * karate.call(cassandra_path + '@delete_store_prices', { "facility_id": facility_id, "item_id": upc })

  # Call SPA Consumer Create API
  * def result = karate.call(spa_feature_path + 'spa_consumer_call.feature', createPayload)
  Then match result.statusCode == 200
  And match result.responseData.responseStatus == 'OK'
  And match result.responseData.responseMessage == 'Successfully processed the SPA data for base UPC: ' + createPayload.baseUpc + ' with price: ' + createPayload.priceRegular + ' and quantity: ' + createPayload.quantity

  # Validate store_prices record in table after Create SPA API request
  * def store_prices_list = karate.call(cassandra_path + '@select_store_prices_wo_filter', { facility_id: facility_id, item_id: upc, effective_date: effective_date_tmp }).store_prices_list
  * match store_prices_list != []
  * def store_prices_row = get[0] store_prices_list
  Then match store_prices_row.item_id == upc
  * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd")
  And match actual_effective_date == effective_date
  And match store_prices_row.epc_display_template_txt == "WhiteTag"
  * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
  And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
  And match store_prices_row.facility_id == facility_id
  And match store_prices_row.coupon_type_cd == "null"
  And match store_prices_row.regular_nfor_cnt == parseInt(createPayload.quantity)
  And match store_prices_row.epc_regular_price_amt == parseFloat(createPayload.priceRegular)
  And match store_prices_row.regular_price_amt == parseFloat(createPayload.priceRegular)
  And match store_prices_row.event_type_cd == "SPA_EPC_NETVALUE_CREATE"
  And match store_prices_row.source_cd == "ngpp-ppcrealtimeprice"

  # Get Desp Kafka message and Validate DESP Kafka message
  And json message = karate.call(desp_consumer_path + '@get_message', { arg: [upc, division, store, "SPA_EPC_NETVALUE_CREATE"] }).message
  Then karate.call(desp_consumer_path + '@validate_upsert_price_info', { "desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": "SPA_EPC_NETVALUE_CREATE" })

  ## UPDATE SPA API
  # Define Update SPA API data
  * def division = updatePayload.divisionNumber
  * def store = updatePayload.storeNumber
  * def upc = updatePayload.baseUpc
  * def effective_date = parser.getDate("yyyy-MM-dd", "UTC")
  * def effective_date_tmp = effective_date + "T00:00:00Z"

  # Get facility id
  * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', { "division": division, "store": store }).facility_id

  # Call SPA Consumer Update API
  * def result = karate.call(spa_feature_path + 'spa_consumer_call.feature', updatePayload)
  Then match result.statusCode == 200
  And match result.responseData.responseStatus == 'OK'
  And match result.responseData.responseMessage == 'Successfully processed the SPA data for base UPC: ' + updatePayload.baseUpc + ' with price: ' + updatePayload.priceRegular + ' and quantity: ' + updatePayload.quantity

  # Validate store_prices record in table after Update SPA API request
  * def store_prices_list = karate.call(cassandra_path + '@select_store_prices_wo_filter', { facility_id: facility_id, item_id: upc, effective_date: effective_date_tmp }).store_prices_list
  * match store_prices_list != []
  * def store_prices_row = get[0] store_prices_list
  Then match store_prices_row.item_id == upc
  * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd")
  And match actual_effective_date == effective_date
  And match store_prices_row.epc_display_template_txt == "WhiteTag"
  * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
  And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
  And match store_prices_row.facility_id == facility_id
  And match store_prices_row.coupon_type_cd == "null"
  And match store_prices_row.regular_nfor_cnt == parseInt(updatePayload.quantity)
  And match store_prices_row.epc_regular_price_amt == parseFloat(updatePayload.priceRegular)
  And match store_prices_row.regular_price_amt == parseFloat(createPayload.priceRegular)
  And match store_prices_row.event_type_cd == "SPA_EPC_NETVALUE_MODIFY"
  And match store_prices_row.source_cd == "ngpp-ppcrealtimeprice"

  # Get Desp Kafka message and Validate DESP Kafka message after Update SPA API
  And json message = karate.call(desp_consumer_path + '@get_message', { arg: [upc, division, store, "SPA_EPC_NETVALUE_MODIFY"] }).message
  Then karate.call(desp_consumer_path + '@validate_upsert_price_info', { "desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": "SPA_EPC_NETVALUE_MODIFY" })

  ## Insert Regular Promo
  * karate.call(test_data_generator_path, { events: [insertPromoPayload] })

  ## RESTORE SPA API
  # Define Restore SPA API data
  * def division = restorePayload.divisionNumber
  * def store = restorePayload.storeNumber
  * def upc = restorePayload.baseUpc
  * def effective_date = parser.getDate("yyyy-MM-dd", "UTC")
  * def effective_date_tmp = effective_date + "T00:00:00Z"

  # Get facility id
  * def facility_id = karate.call(cassandra_path + '@select_dlt_facility_id_xref', { "division": division, "store": store }).facility_id

  # Call SPA Consumer Restore API
  * def result = karate.call(spa_feature_path + 'spa_consumer_call.feature', { requestBody: restorePayload, expectedStatus: 400 })
  Then match result.statusCode == 400
  And match result.responseData.responseStatus == 'BAD_REQUEST'
  And match result.responseData.responseMessage == 'Error Code: 2039 - SPA_RESTORE_CANNOT_BE_APPLIED_DUE_TO_NON_SPA_MODIFIED_RECORD'

  # Validate store_prices record in table after Restore SPA API request
  * def store_prices_list = karate.call(cassandra_path + '@select_store_prices_wo_filter', { facility_id: facility_id, item_id: upc, effective_date: effective_date_tmp }).store_prices_list
  * match store_prices_list != []
  * def store_prices_row = get[0] store_prices_list
  Then match store_prices_row.item_id == upc
  * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd")
  And match actual_effective_date == effective_date
  And match store_prices_row.epc_display_template_txt == "YellowTag"
  * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
  And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
  And match store_prices_row.facility_id == facility_id
  And match store_prices_row.coupon_type_cd == "N"
  And match store_prices_row.regular_nfor_cnt == 1
  And match store_prices_row.epc_regular_price_amt == parseFloat(updatePayload.priceRegular)
  And match store_prices_row.regular_price_amt == parseFloat(createPayload.priceRegular)
  And match store_prices_row.epc_type_txt == "INSERT_LINKED_OFFER"
  And match store_prices_row.event_type_cd == "INSERT_PROMO"
  And match store_prices_row.source_cd == "ngpp-ppcrealtimeprice"

  # Deleting Store Price Item Entry
  * karate.call(cassandra_path + '@delete_store_prices', { "facility_id": facility_id, "item_id": upc })
