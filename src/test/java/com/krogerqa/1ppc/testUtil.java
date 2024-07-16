package com.krogerqa.catman;

import java.text.DateFormat;
import java.text.SimpleDateFormat;
import java.util.Calendar;

public class testUtil {
        public static String getDateWithTimestamp(int plusOrMinusDays,int hours)
        {
            // getting the system date
            Calendar calendar = Calendar.getInstance();
            calendar.add(Calendar.DATE, plusOrMinusDays);
            // Incrementing hours by 5
            calendar.add(Calendar.HOUR_OF_DAY, +hours);

            // getting the date with timestamp
            DateFormat dateFormat = new SimpleDateFormat("MM/dd/yyyy HH:mm:ss");
            return dateFormat.format(calendar.getTime());
        }
    }


