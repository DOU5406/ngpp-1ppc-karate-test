Feature: application level common utilities

  Background:
    * configure ssl = true
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def current_timestamp = parser.getTimestamp()
    * def tes = 10



  Scenario: creating test data

    * def setFacilityID =
          """
             (item) => {
                        var record= [];
                        let timeGap = 0;var payload;
                        var f = calculateFacilityID(item.store,item.division)[0];
                        console.log(f);
                        return f;
              }
          """

    * def createNRecordsForNItems =
          """
             (item) => {
                          var payload;
                          payload = read('classpath:com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json');
                          payload.upc = item.upc;
                          payload.division = item.division;
                          payload.store = item.store;
                          payload.regularPrice = item.regularPrice;
                          payload.regularNFor = item.regularNFor;
                          payload.promoPrice = (item.cpnNo != null) ? item.promoPrice : null;
                          payload.promoNFor = (item.cpnNo != null) ? item.promoNFor : null;
                          payload.maxCpnQty = (item.cpnNo != null) ? item.maxCpnQty : null;
                          payload.cpnNo = (item.cpnNo != null) ? item.cpnNo : null;
                          payload.referencePriceAmt = item.referencePriceAmt;
                          payload.loyaltyFlag = item.loyaltyFlag;
                          payload.labelCode = item.labelCode;
                          payload.effDate = item.effDate;
                          payload.promoEffectiveDate = (item.cpnNo != null) ? item.promoEffectiveDate : null;
                          payload.promoExpirationDate = (item.cpnNo != null) ? item.promoExpirationDate : null;
                          payload.untFtrAm = (item.untFtrAm != null) ? item.untFtrAm : 6;
                          payload.untPrcSizeCd = (item.untPrcSizeCd != null) ? item.untPrcSizeCd : 'A';
                          payload.untOvdCd = (item.untOvdCd != null) ? item.untOvdCd : 'A';
                          payload.easCd = (item.easCd != null) ? item.easCd : null;
                          payload.wicFl = (item.wicFl != null) ? item.wicFl : 'N';
                          payload.depPluNo = (item.depPluNo != null) ? item.depPluNo : '0000';
                          payload.detLoyWgtCd = (item.detLoyWgtCd != null) ? item.detLoyWgtCd : null;
                          payload.prcReqFl = (item.prcReqFl != null) ? item.prcReqFl : 'N';
                          payload.untOvdCd = (item.itmReqFl != null) ? item.itmReqFl : 'N';
                          payload.prcReqFl = (item.newTareCd != null) ? item.newTareCd : '0';
                          payload.rstSlsCd = (item.rstSlsCd != null) ? item.rstSlsCd : '00';
                          payload.fsaFl = (item.fsaFl != null) ? item.fsaFl : 'N';
                          return payload;
                      }
          """

    * def insert_one_ppc_item_attributes =
                """
                (itemattributes) =>
                      {
                        var query ="insert into oneppc.one_ppc_item_attributes (item_id,division,average_weight_per_unit,fc_sell_by,fc_sell_by_override,gtin_14,inactive_flag,modified_ts,order_by,sell_by,unit_of_measure)values("+"'"+itemattributes.upc + "','CORP',"+itemattributes.averageweightperunit+",null,{},'"+itemattributes.upc+"',null,'2024-09-09 19:18:08.000+0000','"+itemattributes.order_by+"','"+itemattributes.sell_by+"','EA');"
                        console.log(query);
                        var store_prices_resultset = Cassandra_Java.executeQuery(cassandra_session,query);
                      }
                """

    * def query_one_ppc_store_prices =
                """
                      function(item,facilityId)
                      {
                        var store_prices_resultset = Cassandra_Java.executeQuery(cassandra_session, "select * from one_ppc_store_prices where facility_id = '"+ facilityId + "' and item_id = '" + item.upc + "' ALLOW FILTERING;");
                        var store_prices_list = Convert_ResultSet.convertCassandraResultSetToJson(store_prices_resultset);
                        return JSON.parse(store_prices_list);
                      }
                """

    * def query_one_ppc_local_price_coupons_epc_lkp =
                """
                      function(facilityId,item)
                      {
                        var coupon_resultset = Cassandra_Java.executeQuery(cassandra_session, "select * from oneppc.one_ppc_local_price_coupons_epc_lkp where facility_id = '" + facilityId + "' and item_id = '" + item + "';");
                        var coupon_resultset_list = Convert_ResultSet.convertCassandraResultSetToJson(coupon_resultset);
                        return JSON.parse(coupon_resultset_list);
                      }
                """

    * def calculateFacilityID =
                """
                      function(store,division)
                      {
                        var dlt_facility_id_xref_rs = Cassandra_Java.executeQuery(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';");
                        var dlt_facility_id_xref_list = Convert_ResultSet.convertCassandraResultSetToJson(dlt_facility_id_xref_rs);
                        return JSON.parse(dlt_facility_id_xref_list);
                      }
                """

    * def query_one_ppc_local_price_linked_offer_details_lkp =
                """
                      function(division,linked_offer_cd)
                      {
                        var one_ppc_local_price_linked_offer_details_lkp_rs = Cassandra_Java.executeQuery(cassandra_session, "select * from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division + "' and linked_offer_cd = '" + linked_offer_cd + "' ALLOW FILTERING;");
                        var one_ppc_local_price_linked_offer_details_lkp_list = Convert_ResultSet.convertCassandraResultSetToJson(one_ppc_local_price_linked_offer_details_lkp_rs);
                        return JSON.parse(one_ppc_local_price_linked_offer_details_lkp_list);
                      }
                """

    * def getEffectiveDate =

        """
                  function(effective_date,item_id)
                  {
                     var ed = parser.parseDate(effective_date,"yyyy-MM-dd\'T\'HH:mm:ss\'Z\'","MM/dd/yyyy");
                     console.log("effective Date is " + ed);
                     var record = karate.filter(generatedPayloads,payload => payload.effDate == ed && payload.upc == item_id);
                     var h = parser.parseDate(record[0].effDate,"MM/dd/yyyy","yyyy-MM-dd").concat("T00:00:00Z");
                     return h;
                  }
        """

    * def getPromoExpirationDate =

        """
                  function(effective_ts,item_id)
                  {
                     var effective_ts_p = parser.parseDate(effective_ts,"yyyy-MM-dd\'T\'HH:mm:ss\'Z\'","MM/dd/yyyy");
                     var record = karate.filter(generatedPayloads,payload => payload.effDate == effective_ts_p && payload.upc == item_id);
                     var parsed_promo_expiration_ts_c = record[0].promoExpirationDate !=null ? parser.parseDate(record[0].promoExpirationDate,"MM/dd/yyyy","yyyy-MM-dd").concat("T04:59:59.999Z") : "null";
                     return parsed_promo_expiration_ts_c;
                  }
        """

    * def calculate_equalized_price_denomination =

        """
                  function(unit_size_cd,unit_per_cd,price_amt,nfor_cnt,unit_factor_amt)
                  {
                      var factorCodes = {"AB":0.0625, "AC":0.03125, "AG":0.0625, "DE":0.01, "DF":1, "GC":0.5, "DH":0.02, "AL":0.029577048, "CL":0.943396226, "GL":0.473933649, "ML":0.001, "BA":16, "CA":32, "CG":2, "ED":100, "FD":50, "GA":16, "HD":50};
                      var unit_size_cd = isNaN(unit_size_cd) ? String(unit_size_cd) : unit_size_cd ;
                      var equalized_price_amt =(factorCodes[unit_size_cd.concat(unit_per_cd)] != null) ? (price_amt/nfor_cnt) / (factorCodes[unit_size_cd.concat(unit_per_cd)] * unit_factor_amt) : (price_amt/nfor_cnt) / (unit_factor_amt * 1);
                      return (equalized_price_amt > 0.999944) ? "DOLLAR" : "CENT";
                  }
        """

    * def calculate_display_template_txt =

                    """
                        function(loyaltyFlag,promoNFor,promoPrice,labelCode,referencePrice)
                        {
                          var displayTemplate,label_Code;
                          displayTemplate = (loyaltyFlag.toUpperCase() && promoNFor != "null" && promoNFor > 1) ? "BOGO-1" : "BOGO";
                          label_Code = labelCode.match("[Rr][0-9]{3}") != null ? "R014" : labelCode.match("[Nn][0-9]{3}") != null ? "NEWI" : labelCode.toUpperCase();
                          switch(label_Code)
                          {
                            case "NULL":
                              displayTemplate = promoPrice != "NULL" ? "YellowTag" : "WhiteTag";
                              break;
                            case "TWTR":
                              displayTemplate = referencePrice != "NULL" ? "NewLowPrice" : "EveryDayLowPrice";
                              break;
                            case "EDLP":
                              displayTemplate = "EveryDayLowPrice";
                              break;
                            case "ELOA":
                              displayTemplate = "LowPrice";
                              break;
                            case "CLOS":
                              displayTemplate = "CloseOut";
                              break;
                            case "PFS1":
                            case "ADVT":
                              displayTemplate = "YellowTag";
                              break;
                            case "WQTE":
                            case "WQTY":
                              displayTemplate = "MustBuy";
                              break;
                            case "NEWI":
                              displayTemplate = "NewItem";
                              break;
                            case "R014":
                              displayTemplate = "WhiteTag";
                              break;
                            default:
                              displayTemplate = promoPrice != "null" ? "YellowTag" : "WhiteTag";
                          }
                          return displayTemplate;
                        }
                    """

    * def one_ppc_local_price_coupons_epc_lkp =
            """
                  function(facility_id,item_id)
                  {
                      return app_util.query_one_ppc_local_price_coupons_epc_lkp(facility_id,item_id);
                  }
            """