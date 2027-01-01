package com.rafiqmuslim.rafiq_al_muslim;

import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.content.Context;
import android.icu.util.Calendar;
import android.icu.util.IslamicCalendar;
import android.widget.RemoteViews;

/** أداة الشاشة الرئيسية: الساعة والتاريخ الميلادي والهجري (أم القرى) */
public class HijriWidget extends AppWidgetProvider {
    private static final String[] MONTHS = {"محرم", "صفر", "ربيع الأول", "ربيع الآخر", "جمادى الأولى", "جمادى الآخرة", "رجب", "شعبان", "رمضان", "شوال", "ذو القعدة", "ذو الحجة"};

    @Override
    public void onUpdate(Context context, AppWidgetManager manager, int[] ids) {
        IslamicCalendar c = new IslamicCalendar();
        c.setCalculationType(IslamicCalendar.CalculationType.ISLAMIC_UMALQURA);
        c.setTimeInMillis(System.currentTimeMillis());
        String date = c.get(Calendar.DAY_OF_MONTH) + " " + MONTHS[c.get(Calendar.MONTH)] + " " + c.get(Calendar.YEAR) + " هـ";
        String pkg = context.getPackageName();
        RemoteViews views = new RemoteViews(pkg, context.getResources().getIdentifier("hijri_widget", "layout", pkg));
        views.setTextViewText(context.getResources().getIdentifier("hijri", "id", pkg), date);
        manager.updateAppWidget(ids, views);
    }
}
