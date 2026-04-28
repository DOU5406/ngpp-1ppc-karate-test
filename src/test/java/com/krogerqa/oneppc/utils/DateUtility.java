package com.krogerqa.oneppc.utils;

import com.intuit.karate.Logger;
import com.intuit.karate.StringUtils;

import java.time.*;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.TimeZone;

public class DateUtility {

    private static final Logger log = new Logger(DateUtility.class);


    public static String parseDate(String date, String targetFormat) {
        if (date != null || !date.isEmpty()) {
            if (date.matches("^\\d{4}-\\d{2}-\\d{2}\\s\\d{2}:\\d{2}:\\d{2}.\\d{3}$")) {
                return parseDate(date, "yyyy-MM-dd HH:mm:ss.SSS", targetFormat);
            } else if (date.matches("^\\d{4}-\\d{2}-\\d{2}\\s\\d{2}:\\d{2}:\\d{2}.\\d{2}$")) {
                return parseDate(date, "yyyy-MM-dd HH:mm:ss.SS", targetFormat);
            } else if (date.matches("^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}.\\d{3}Z$")) {
                return parseDate(date, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", targetFormat);
            } else if (date.matches("^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{6}Z$")) {
                return parseDate(date, "yyyy-MM-dd'T'HH:mm:ssssss'Z'", targetFormat);
            } else if (date.matches("^\\d{2}\\/\\d{2}\\/\\d{4}$")) {
                return parseDate(date, "MM/dd/yyyy", targetFormat);
            } else if (date.matches("^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}.\\d{9}Z$")) {
                return parseDate(date, "yyyy-MM-dd'T'HH:mm:ss.nnnnnnnn'Z'", targetFormat);
            } else if (date.matches("^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}.\\d{6}Z$")) {
                return parseDate(date, "yyyy-MM-dd'T'HH:mm:ss.nnnnnn'Z'", targetFormat);
            } else if (date.matches("^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}.\\d{3}\\+\\d{2}:\\d{2}$")) {
                return parseDate(date, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", targetFormat);
            } else if (date.matches("^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$")) {
                return parseDate(date, "yyyy-MM-dd'T'HH:mm:ss'Z'", targetFormat);
            } else if (date.matches("^\\d{4}-\\d{2}-\\d{2}$")) {
                // Date-only format (YYYY-MM-DD)
                return parseDate(date, "yyyy-MM-dd", targetFormat);
            } else if (date.matches("^\\d{4}-\\d{2}-\\d{2} \\d{2}:\\d{2}:\\d{2}.\\d{1}$")) {
                return parseDate(date, "yyyy-MM-dd HH:mm:ss.S", targetFormat);
            } else {
                return parseDate(date, "yyyy-MM-dd HH:mm:ss.SSS", targetFormat);
            }
        }
        return null;
    }

    /**
     * converts string into date format
     *
     * @param date
     * @return
     */
    public static String parseDate(String date, String sourceFormat, String targetFormat) {
        return parseDate(date, sourceFormat, targetFormat, 0);
    }

    /**
     * converts string into date format minus/plus days
     *
     * @param date
     * @return
     */
    public static String parseDate(String date, String sourceFormat, String targetFormat, int minusPlusDays) {
        try {
            if (!StringUtils.isBlank(date)) {
                DateTimeFormatter formatter = DateTimeFormatter.ofPattern(sourceFormat);
                DateTimeFormatter toFormat = DateTimeFormatter.ofPattern(targetFormat);

                // Check if the format contains time components
                boolean hasTimeComponent = sourceFormat.contains("H") || sourceFormat.contains("h") ||
                                         sourceFormat.contains("m") || sourceFormat.contains("s");

                if (hasTimeComponent) {
                    // Use LocalDateTime for formats with time components
                    LocalDateTime dateTime = LocalDateTime.parse(date, formatter);
                    if (minusPlusDays > 0) {
                        return dateTime.plusDays(minusPlusDays).format(toFormat);
                    } else if (minusPlusDays < 0) {
                        int days = minusPlusDays * -1;
                        return dateTime.minusDays(days).format(toFormat);
                    } else {
                        return dateTime.format(toFormat);
                    }
                } else {
                    // Use LocalDate for date-only formats
                    LocalDate dateTime = LocalDate.parse(date, formatter);
                    if (minusPlusDays > 0) {
                        return dateTime.plusDays(minusPlusDays).format(toFormat);
                    } else if (minusPlusDays < 0) {
                        int days = minusPlusDays * -1;
                        return dateTime.minusDays(days).format(toFormat);
                    } else {
                        return dateTime.format(toFormat);
                    }
                }
            }
        } catch (DateTimeParseException e) {
            log.error("Failed to parse date: {} from format: {} to format: {}. {}", date, sourceFormat, targetFormat, e.getMessage());
        }
        return null;
    }

    /**
     * converts string into datetime format minus/plus days
     *
     * @param date
     * @return
     */
    public static String parseDateTime(String date, String sourceFormat, String targetFormat) {
        return parseDateTime(date, sourceFormat, targetFormat, 0);
    }

    public static String parseDateTime(String date, String sourceFormat, String targetFormat, int minusPlusDays) {
        try {
            if (!StringUtils.isBlank(date)) {
                DateTimeFormatter formatter = DateTimeFormatter.ofPattern(sourceFormat);
                DateTimeFormatter toFormat = DateTimeFormatter.ofPattern(targetFormat);
                LocalDateTime dateTime = LocalDateTime.parse(date, formatter);

                if (minusPlusDays > 0) {
                    return dateTime.plusDays(minusPlusDays).format(toFormat);
                } else if (minusPlusDays < 0) {
                    int days = minusPlusDays * -1;
                    return dateTime.minusDays(days).format(toFormat);
                } else {
                    return dateTime.format(toFormat);
                }
            }
        } catch (DateTimeParseException e) {
            log.error("Failed to parse date: {} from format: {} to format: {}. {}", date, sourceFormat, targetFormat, e.getMessage());
        }
        return null;
    }

    /**
     * converts string into date format considering timezone
     *
     * @param date
     * @return
     */
    public static String parseDate(String date, String sourceFormat, String targetFormat, String toTimezone) {
        try {
            //Set current and target date formats
            DateTimeFormatter formatter = DateTimeFormatter.ofPattern(sourceFormat);
            DateTimeFormatter toFormat = DateTimeFormatter.ofPattern(targetFormat);
            //Set date with current format
            LocalDate localDate = LocalDate.parse(date, formatter);
            //Get system timezone
            String currentTimeZone = TimeZone.getDefault().getID();
            //Set generic time and system timezone into date
            ZonedDateTime sourceZonedDateTime = localDate.atTime(14,00,00).atZone(ZoneId.of(currentTimeZone));
            //Convert the timezone
            ZonedDateTime targetZonedDateTime = sourceZonedDateTime.withZoneSameInstant(ZoneId.of(toTimezone));
            //Return date in target format
            return targetZonedDateTime.format(toFormat);
        } catch (DateTimeParseException e) {
            log.error("Failed to parse date: {} from format: {} to format: {}. {}", date, sourceFormat, targetFormat, e.getMessage());
        }
        return null;
    }

    /**
     * gets date in format
     * @param targetFormat
     * @return
     */
    public static String getDate(String targetFormat) {
        try {
            DateTimeFormatter dateFormatter = DateTimeFormatter.ofPattern(targetFormat);
            LocalDate currentDate = LocalDate.now();
            return dateFormatter.format(currentDate);
        } catch (DateTimeParseException e) {
            log.error("Failed to get date in format: {}. {}", targetFormat, e.getMessage());
        }
        return null;
    }

    public static String getDate(String targetFormat, int minusPlusDays) {
        return parseDate(getDate(targetFormat), targetFormat, targetFormat, minusPlusDays);
    }

    /**
     * gets date in format
     * @param targetFormat
     * @return
     */
    public static String getDate(String targetFormat, String timezone) {
        try {
            DateTimeFormatter dateFormatter = DateTimeFormatter.ofPattern(targetFormat);
            LocalDateTime currentDate = LocalDateTime.now();
            //Get system timezone
            String currentTimeZone = TimeZone.getDefault().getID();
            //Set generic time and system timezone into date
            ZonedDateTime sourceZonedDateTime = currentDate.atZone(ZoneId.of(currentTimeZone));
            //Convert the timezone
            ZonedDateTime targetZonedDateTime = sourceZonedDateTime.withZoneSameInstant(ZoneId.of(timezone));
            //Return date in target format
            return targetZonedDateTime.format(dateFormatter);
        } catch (DateTimeParseException e) {
            log.error("Failed to get date in format: {}. {}", targetFormat, e.getMessage());
        }
        return null;
    }

    /**
     * gets currentTimestamp
     * @return
     */
    public static long getTimestamp() {
        try {
            return Instant.now().toEpochMilli();
        } catch (DateTimeParseException e) {
            log.error("Failed to get current timestamp. {}", e.getMessage());
        }
        return 0;
    }
}
