import json

# Base template for a day
def create_day(day_num, weekday_en, weekday_ta, tamil_day, events=None, notes="சாதாரண நாள்.", **flags):
    if events is None:
        events = []
    
    day_data = {
        "englishDay": day_num,
        "weekdayNameEn": weekday_en,
        "weekdayNameTa": weekday_ta,
        "tamilYearNameTa": "விசுவாவசு",
        "tamilMonthNameTa": "மார்கழி" if day_num <= 13 else "தை",
        "tamilDay": tamil_day,
        "thithiTa": "சாதாரண திதி",
        "nakshatramTa": "சாதாரண நட்சத்திரம்",
        "yogamTa": "சாதாரண யோகம்",
        "nokkuTypeTa": "சமநோக்கு நாள்",
        "moonPhaseTa": "சாதாரண",
        "isChandraDarisanam": False,
        "muhurthamSlots": [
            {"start": "07:00", "end": "07:45"},
            {"start": "11:00", "end": "11:45"}
        ],
        "events": events,
        "isPournami": flags.get("isPournami", False),
        "isAmavasai": flags.get("isAmavasai", False),
        "isEkadasi": flags.get("isEkadasi", False),
        "isPradosham": flags.get("isPradosham", False),
        "isKarthigai": flags.get("isKarthigai", False),
        "isShasti": flags.get("isShasti", False),
        "isSankataharaChaturthi": flags.get("isSankataharaChaturthi", False),
        "isThiruvonam": flags.get("isThiruvonam", False),
        "isKariNaal": flags.get("isKariNaal", False),
        "notesTa": notes
    }
    return day_data

# Generate all 31 days for January
weekdays_en = ["Thursday", "Friday", "Saturday", "Sunday", "Monday", "Tuesday", "Wednesday"]
weekdays_ta = ["வியாழன்", "வெள்ளி", "சனி", "ஞாயிறு", "திங்கள்", "செவ்வாய்", "புதன்"]

january_days = []

# Add all 31 days
for i in range(1, 32):
    weekday_index = (i + 2) % 7  # January 1, 2026 is Thursday (index 0)
    tamil_day = 17 + i
    
    events = []
    notes = "சாதாரண நாள்."
    flags = {}
    
    # Add special events for specific dates
    if i == 1:
        events = [{"nameTa": "புத்தாண்டு (New Year)", "types": ["Observance", "GovernmentHoliday"], "descriptionTa": "ஆங்கில புத்தாண்டு நாள் - அரசு விடுமுறை."}]
        notes = "தைப்பூசம் அரசு விடுமுறை."
    elif i == 2:
        events = [{"nameTa": "மகா சஷ்டி விரதம்", "types": ["ReligiousObservance"], "descriptionTa": "சஷ்டி விரதத்திற்கு உகந்த நாள்."}]
        flags = {"isPradosham": True, "isShasti": True}
    elif i == 3:
        flags = {"isPournami": True, "isSankataharaChaturthi": True}
    elif i == 5:
        events = [{"nameTa": "சங்கடஹர சதுர்த்தி", "types": ["ReligiousObservance"], "descriptionTa": "சங்கடஹர சதுர்த்தி விரதம்."}]
        flags = {"isKarthigai": True, "isShasti": True, "isSankataharaChaturthi": True}
    elif i == 14:
        events = [{"nameTa": "தைப் பொங்கல் (Thai Pongal)", "types": ["HinduFestival", "GovernmentHoliday"], "descriptionTa": "அறுவடைத் திருநாள் (பொங்கல்) - சூரியன் மகர ராசிக்கு நுழையும் தினம்."}]
        flags = {"isEkadasi": True}
    elif i == 18:
        events = [{"nameTa": "தை அமாவாசை", "types": ["ReligiousObservance"], "descriptionTa": "தை மாத அமாவாசை தின வழிபாடு."}]
        flags = {"isAmavasai": True}
    elif i == 26:
        events = [{"nameEn": "Republic Day", "nameTa": "குடியரசு தினம்", "types": ["GovernmentHoliday","Observance"], "descriptionTa": "இந்திய குடியரசு தினம் (26 ஜனவரி)."}]
        notes = "குடியரசு தின அரசு விடுமுறை (region-wise)."
    
    day = create_day(
        i, 
        weekdays_en[weekday_index], 
        weekdays_ta[weekday_index], 
        tamil_day, 
        events=events, 
        notes=notes, 
        **flags
    )
    january_days.append(day)

# Create the complete calendar structure
calendar_data = {
    "yearEn": 2026,
    "yearNameTa": "விசுவாவசு",
    "months": [
        {
            "monthEn": 1,
            "monthNameEn": "January",
            "monthNameTa": "மார்கழி / தை",
            "days": january_days
        }
    ]
}

# Write to file
with open('assets/calendar_data.json', 'w', encoding='utf-8') as f:
    json.dump(calendar_data, f, ensure_ascii=False, indent=2)

print("Calendar data generated successfully!")
