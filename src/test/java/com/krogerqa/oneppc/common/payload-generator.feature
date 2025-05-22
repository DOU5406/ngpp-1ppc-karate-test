Feature: create test payloads

  Background:
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')

  @test_data_generator
  Scenario: Test data generator
    # This array will store the collection of final payloads
    * def final_payloads = []

    # This function removes the '#notpresent' key, value pairs from the table
    * def removeNotPresent =
      """
      function(json) {
        var cleaned = {};
        karate.forEach(Object.keys(json), function(key) {
          if (json[key] != '#notpresent') {
            cleaned[key] = json[key]}
        });
        return cleaned}
      """
    # This function merges the json objects created from the table into the required sample event payloads
    * def merge_payloads =
      """
      function(json) {
        var cleaned = removeNotPresent(json)
        switch (json.event) {
          case 'UPSERT_PRICE_INFO':
            var sample_json = read('classpath:com/krogerqa/oneppc/data/upsert_price_info.json');
            var merged = karate.merge(sample_json, cleaned);
            delete merged.event;
            break;
          case 'DELETE_PRICE_INFO':
            var sample_json = read('classpath:com/krogerqa/oneppc/data/delete_price_info.json');
            var merged = karate.merge(sample_json, cleaned);
            delete merged.event;
            break;
          case 'INSERT_REGULAR':
            var sample_json = read('classpath:com/krogerqa/oneppc/data/insert_regular.json');
            var merged_tmp = karate.merge(sample_json.emergencyPriceChanges[0], cleaned);
            delete merged_tmp.event;
            sample_json.emergencyPriceChanges[0] = merged_tmp;
            var merged = sample_json;
            break;
          case 'INSERT_REGULAR_WITH_PROMO_DELETE':
            var sample_json = read('classpath:com/krogerqa/oneppc/data/insert_regular_with_promo_delete.json');
            var merged_tmp = karate.merge(sample_json.emergencyPriceChanges[0], cleaned);
            delete merged_tmp.event;
            sample_json.emergencyPriceChanges[0] = merged_tmp;
            var merged = sample_json;
            break;
          case 'INSERT_PROMO':
            var sample_json = read('classpath:com/krogerqa/oneppc/data/insert_promo.json');
            var merged_tmp = karate.merge(sample_json.emergencyPriceChanges[0], cleaned);
            delete merged_tmp.event;
            sample_json.emergencyPriceChanges[0] = merged_tmp;
            var merged = sample_json;
            break;
          case 'INSERT_LINKED_OFFER':
            var sample_json = read('classpath:com/krogerqa/oneppc/data/insert_linked_offer.json');
            var merged_tmp = karate.merge(sample_json.emergencyPriceChanges[0], cleaned);
            delete merged_tmp.event;
            sample_json.emergencyPriceChanges[0] = merged_tmp;
            var merged = sample_json;
            break;
          case 'INSERT_REGULAR_BY_LINKED_OFFER':
            var sample_json = read('classpath:com/krogerqa/oneppc/data/insert_regular_by_linked_offer.json');
            var merged_tmp = karate.merge(sample_json.emergencyPriceChanges[0], cleaned);
            delete merged_tmp.event;
            sample_json.emergencyPriceChanges[0] = merged_tmp;
            var merged = sample_json;
            break;
          case 'INSERT_CENTSOFF_BY_LINKED_OFFER':
            var sample_json = read('classpath:com/krogerqa/oneppc/data/insert_centsoff_by_linked_offer.json');
            var merged_tmp = karate.merge(sample_json.emergencyPriceChanges[0], cleaned);
            delete merged_tmp.event;
            sample_json.emergencyPriceChanges[0] = merged_tmp;
            var merged = sample_json;
            break;
          case 'INSERT_PERCENTOFF_BY_LINKED_OFFER':
            var sample_json = read('classpath:com/krogerqa/oneppc/data/insert_percentoff_by_linked_offer.json');
            var merged_tmp = karate.merge(sample_json.emergencyPriceChanges[0], cleaned);
            delete merged_tmp.event;
            sample_json.emergencyPriceChanges[0] = merged_tmp;
            var merged = sample_json;
            break;
          case 'DELETE_PROMO':
            var sample_json = read('classpath:com/krogerqa/oneppc/data/delete_promo.json');
            var merged_tmp = karate.merge(sample_json.emergencyPriceChanges[0], cleaned);
            delete merged_tmp.event;
            sample_json.emergencyPriceChanges[0] = merged_tmp;
            var merged = sample_json;
            break;
          case 'SPA_EPC_NETVALUE_MODIFY':
            var sample_json = read('classpath:com/krogerqa/oneppc/data/spa_epc_netvalue_modify.json');
            var merged_tmp = karate.merge(sample_json.jsonPayload, cleaned);
            delete merged_tmp.event;
            sample_json.jsonPayload = merged_tmp;
            var merged = sample_json;
            break;
          case 'SPA_EPC_NETVALUE_CREATE':
            var sample_json = read('classpath:com/krogerqa/oneppc/data/spa_epc_netvalue_create.json');
            var merged_tmp = karate.merge(sample_json.jsonPayload, cleaned);
            delete merged_tmp.event;
            sample_json.jsonPayload = merged_tmp;
            var merged = sample_json;
            break;
          case 'PRICING_SERVICE':
            var sample_json = read('classpath:com/krogerqa/oneppc/data/pricing_service.json');
            var merged_tmp = karate.merge(sample_json.filter, cleaned);
            delete merged_tmp.event;
            sample_json.filter = merged_tmp;
            var merged = sample_json;
            break;
          case 'REGIONAL_REGULAR':
            var sample_json = read('classpath:com/krogerqa/oneppc/data/upsert_regional_regular.json');
            var merged = karate.merge(sample_json, cleaned);
            delete merged.event;
            break;
          case 'SPA_MODERNIZATION':
            var sample_json = read('classpath:com/krogerqa/oneppc/data/spa_modernization.json');
            var merged = karate.merge(sample_json, cleaned);
            delete merged.event;
            break;
          case 'LINKED_OFFER_UPSERT_DETAILS':
            var sample_json = read('classpath:com/krogerqa/oneppc/data/linked_offer_upsert.json');
            var merged = karate.merge(sample_json, cleaned);
            delete merged.event;
            break;
          case 'LINKED_OFFER_DELETE_DETAILS':
            var sample_json = read('classpath:com/krogerqa/oneppc/data/linked_offer_delete.json');
            var merged = karate.merge(sample_json, cleaned);
            delete merged.event;
            break;
          case 'REM_UPSERT':
            var sample_json = read('classpath:com/krogerqa/oneppc/data/rem.json');
            var merged = karate.merge(sample_json, cleaned);
            delete merged.event;
            break;
          default: karate.log('Event is unknown');
        }
        final_payloads.push(merged);
      }
      """

    # call the merge function to produce the new payloads from the sample payloads
    * karate.forEach(events, merge_payloads)

    @basket_test_data_generator
    Scenario: Basket Test data generator
      * def set_item_attributes =
        """
        function(event) {
          karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_item_attribute', {item_id: event.item_id});
          karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@insert_item_attribute', {json: event});
        }
        """

      * def set_upsert_price_info =
        """
        function(event) {
          var upc = event.upc;
          var division = event.division;
          var store = event.store;
          //Get facility id
          var facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id
          //Validate event applied
          karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"});
        }
        """

      * def set_regional_regular_update =
        """
        function(event) {
          var upc = event.upc;
          var cluster_code = event.clusterCode;
          var effective_date = parser.parseDate(event.effectiveDate, "yyyy-MM-dd'T'00:00:00'Z'");
          //Validate event applied
          karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_regional_combined_prices', {"cluster_code": cluster_code, "item_id": upc, "effective_date": effective_date});
        }
        """

      * def set_linked_offer_upsert =
        """
        function(event) {
          var division = event.cpurKma;
          var linked_offer_cd = event.cpurCoupon;
          //Validate linked offer applied
          karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": linked_offer_cd});
        }
        """

      * def set_spa_epc_netvalue_create_modify =
        """
        function(event) {
          var upc = event.jsonPayload.itemId[0]
          var division = event.jsonPayload.division
          var store = event.jsonPayload.store
          var type = event.type
          //Get facility id
          var facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id
          //Validate event applied
          karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": type})
        }
        """

      * def set_epcs =
        """
        function(event) {
          var division = event.emergencyPriceChanges[0].division;
          var store = event.emergencyPriceChanges[0].store;
          var type = event.emergencyPriceChanges[0].eventType;
          var cpn = event.emergencyPriceChanges[0].linkedOffer != undefined ? "00100000" + event.emergencyPriceChanges[0].linkedOffer : null;
          var upc = event.emergencyPriceChanges[0].itemId !== undefined ? event.emergencyPriceChanges[0].itemId : find_gtin_from_previous_events_for_epc(events_array, cpn);
          //Get facility id
          var facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id
          //Validate event applied
          karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": type});
        }
        """

      #Find gtin from previous events (UPSERT_PRICE_INFO, SPA_EPC_NETVALUE_CREATE, SPA_EPC_NETVALUE_MODIFY)
      * def find_gtin_from_previous_events_for_epc =
        """
        function(events, linked_offer) {
          //events_array is defined at scenario level
          if (events_array.length) {
            for (const event of events) {
              if ((event.type == 'UPSERT_PRICE_INFO' && event.cpnNo == cpn) || (event.type == 'SPA_EPC_NETVALUE_CREATE' || event.type == 'SPA_EPC_NETVALUE_MODIFY' && event.linkCode == cpn)) {
                return event.type == 'UPSERT_PRICE_INFO' && event.cpnNo == linked_offer ? event.upc : event.jsonPayload.itemId[0];
              } else {
                return '';
              }
            }
          }
        }
        """

      #Locate last event and check if event applied in its respective table
      * def check_last_event_applied =
        """
        function(array) {
          var last_event_position = karate.sizeOf(array) - 1;
          var event = array[last_event_position];
          var eventHeaderFound = event.eventHeader !== undefined;

          if (eventHeaderFound && event.eventHeader.type == 'UPSERT_PRICE_INFO') {
              set_upsert_price_info(event);
          } else if (eventHeaderFound && event.eventHeader.type == 'DELETE_PRICE_INFO' ) {
              karate.log("DELETE_PRICE_INFO Event applied check not implemented yet.");
          } else if (eventHeaderFound && event.eventHeader.type == 'REGIONAL_REGULAR_UPDATE') {
              set_regional_regular_update(event);
          } else if (eventHeaderFound && event.eventHeader.type == 'REGIONAL_REGULAR_DELETE') {
              karate.log("REGIONAL_REGULAR_DELETE Event applied check not implemented yet.")
          } else if (eventHeaderFound && event.eventHeader.type == 'LINKED_OFFER_UPSERT_DETAILS') {
              set_linked_offer_upsert(event);
          } else if (eventHeaderFound && event.eventHeader.type == 'BASE_TRAILER_INSERT') {
              karate.log("BASE_TRAILER_INSERT Event applied check not implemented yet.")
          } else if (eventHeaderFound && event.eventHeader.type == 'BASE_TRAILER_DELETE') {
              karate.log("BASE_TRAILER_DELETE Event applied check not implemented yet.")
          } else if (event.type !== undefined && (event.type == 'SPA_EPC_NETVALUE_CREATE' || event.type == 'SPA_EPC_NETVALUE_MODIFY')) {
              set_spa_epc_netvalue_create_modify(event);
          } else if (event.type !== undefined && event.type == 'UPSERT_ITEM_ATTR') {
              karate.log("UPSERT_ITEM_ATTR Event applied check not implemented yet.");
          } else if (event.hasOwnProperty('emergencyPriceChanges')) {
              set_epcs(event);
          } else {
            karate.log("Invalid event");
          }
        }
        """

      * def produce_events =
        """
        function(event) {
          var eventHeaderFound = event.eventHeader !== undefined;

          if (eventHeaderFound && event.eventHeader.type == 'UPSERT_PRICE_INFO') {
              karate.call('classpath:com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', event);
          } else if (eventHeaderFound && event.eventHeader.type == 'DELETE_PRICE_INFO' ) {
              karate.call('classpath:com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', event)
          } else if (eventHeaderFound && event.eventHeader.type == 'REGIONAL_REGULAR_UPDATE') {
              karate.call('classpath:com/krogerqa/oneppc/regional/regular/features/upsert_regional_regular.feature', event);
          } else if (eventHeaderFound && event.eventHeader.type == 'REGIONAL_REGULAR_DELETE') {
              karate.call('classpath:com/krogerqa/oneppc/regional/regular/features/delete_regional_regular.feature', event)
          } else if (eventHeaderFound && event.eventHeader.type == 'LINKED_OFFER_UPSERT_DETAILS') {
              karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', event);
          } else if (eventHeaderFound && event.eventHeader.type == 'BASE_TRAILER_INSERT') {
              karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@insert_base_trailer_lkp', {"trailer_item_id": event.trailer_item_id, "base_item_id": event.base_item_id})
          } else if (eventHeaderFound && event.eventHeader.type == 'BASE_TRAILER_DELETE') {
              karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@delete_base_trailer_lkp', {"trailer_item_id": event.trailer_item_id})
          } else if (event.type !== undefined && (event.type == 'SPA_EPC_NETVALUE_CREATE' || event.type == 'SPA_EPC_NETVALUE_MODIFY')) {
              karate.call('classpath:com/krogerqa/oneppc/nonposh/spa/features/spa.feature', event);
          } else if (event.type !== undefined && event.type == 'UPSERT_ITEM_ATTR') {
              set_item_attributes(event);
          } else if (event.hasOwnProperty('emergencyPriceChanges')) {
              karate.call('classpath:com/krogerqa/oneppc/nonposh/epc/features/epc.feature', event);
          } else {
            karate.log("Invalid event");
          }
        }
        """

      # call the create_data with the events array to Create/Delete the Basket Test Data
      * karate.forEach(events, produce_events)
      * check_last_event_applied(events)
