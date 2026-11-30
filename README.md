# Smart Transit Monitor: Public Transport Reliability and Delay Monitoring System

**Student:** Uwase Channel  
**Student ID:** 20251SEN130  
**Course:** INSY 8311 – Database Development with PL/SQL  
**Instructor:** Eric Maniraguha

## Problem statement
Public transport passengers in Kigali may experience uncertainty when buses depart or arrive later than scheduled. Smart Transit Monitor compares published schedules with recorded observations to identify delay patterns and assess route reliability.

## Objectives
**Main objective:** Develop a database-supported system for monitoring and analyzing bus service reliability on selected Kigali routes.

**Specific objectives**
1. Obtain route, stop, and schedule reference data.
2. Collect actual departure and arrival observations.
3. Calculate delays and on-time performance.
4. Present reliability indicators through an Oracle APEX dashboard.

## Data source
- Kigali GTFS: https://hub.tumidata.org/dataset/gtfs-kigali
- Kigali Bus Services routes: https://kigalibusservices.rw/routes/
- NISR report: https://statistics.gov.rw/sites/default/files/documents/2025-05/EICV7_Thematic%20Report%20Amenities%20and%20Utilities%20%281%29.pdf
- Student-collected observations from three selected Kigali routes.

**Limitation:** The available GTFS feed has historical service dates (2019–2021). It is a schedule reference, not a live feed. Actual delay analysis depends on observations collected by the student. No observations are claimed as already collected.

## Planned innovation
An Oracle APEX interactive dashboard connected to the Oracle database, showing average delay, on-time percentage, route comparisons, peak/off-peak patterns, and filtered observations. PL/SQL will enforce business rules and calculations.

## Planned tables
ROUTE, STOP, ROUTE_STOP, SCHEDULED_TRIP, TRIP_OBSERVATION, DELAY_SUMMARY.

## Planned PL/SQL features
Procedures, functions, cursors, packages, triggers, and exception handling.

## References
- Rezazada, M., Nassir, N., Tanin, E., & Ceder, A. (2024). Bus bunching: A comprehensive review from demand, supply, and decision-making perspectives. Transport Reviews, 44(4), 766–790. https://doi.org/10.1080/01441647.2024.2313969
- Xuan, Y., Argote, J., & Daganzo, C. F. (2011). Dynamic bus holding strategies for schedule reliability: Optimal linear control and performance analysis. Transportation Research Part B: Methodological, 45(10), 1831–1845. https://doi.org/10.1016/j.trb.2011.07.011
- National Institute of Statistics of Rwanda. (2025). EICV7 thematic report: Amenities and utilities. https://statistics.gov.rw/sites/default/files/documents/2025-05/EICV7_Thematic%20Report%20Amenities%20and%20Utilities%20%281%29.pdf
- Kigali Bus Services. (n.d.). Routes. https://kigalibusservices.rw/routes/
- Digital Transport for Africa. (n.d.). Kigali GTFS dataset. TUMI Datahub. https://hub.tumidata.org/dataset/gtfs-kigali
- Oracle. (2026). Visualizing and analyzing data. Oracle APEX Documentation. https://docs.oracle.com/en/database/oracle/apex/26.1/apxdc/visualizing-and-analyzing-data.html



## Phase I – Business Process Modeling

**Selected business process:** Trip Observation, Delay Calculation and Reliability Reporting. A Field Observer records the actual departure or arrival time of a scheduled bus trip at a stop; the system validates the record, calculates the delay and on-time status with PL/SQL, summarises results by route, stop, date and period, and presents them to the Transit Planner on an Oracle APEX dashboard. Actors: Kigali Bus Services / GTFS feed, Data Administrator, Field Observer, Smart Transit Monitor system, Transit Planner.

**Modeling tool used:** diagrams.net (draw.io)  <!-- change if you use Lucidchart or Canva -->

**Published diagram link:** <https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&highlight=0000ff&edit=_blank&layers=1&nav=1&title=Smart_Transit_Monitor_Process.drawio&dark=auto#R%3Cmxfile%3E%3Cdiagram%20name%3D%22Page-1%22%20id%3D%229n60j3fAyQjLIcbZPyo4%22%3E7V1bd6O2Fv41Xqt9CAtJIOAxzu10NdOTM2lPp4%2FYKDZnsHExzqW%2F%2FkiAsBGKwVjCOBk%2FzNiyULC%2Bfd9bmxG6WrzeJf5q%2FiUOSDSCZvA6QtcjCAFwEP2PjbzxEbMYmSVhkI%2BZ24HH8B9STOSjmzAg62IsH0rjOErDVXVwGi%2BXZJpWxvwkiV%2Bq057iKKgMrPwZqdwGG3ic%2BhGpTfszDNJ5%2BTN2pv%2BLhLN58addu%2Fhi4fPJxcB67gfxy84QuhmhqySO0%2Fzd4vWKRGz3qvty%2B8635Y0lZJm2ueDxl29347vwN%2Bj8A%2B4ml%2F69%2B3R%2FIVmlGFqnb3wPknizDAhbxhyh8cs8TMnjyp%2Byb18o7HRsni4i%2BgnQt%2Bs0ib%2BTqziKEzoSsZ25CPzk%2B08jiMzsNYJX9P1t9vqZXvEURpF8fj4nn4%2BzF5uf39%2BzH22K%2B%2Fs1nPlRSMfGm%2FUIYn%2FBbmk5Wa%2ByyTiiP2wchM%2F07Yy9fSTJczilRMU27JZPoG935kguu%2Fv99pFeckvoTrxzTXZfJEnJ685WFmjckXhB0uSNTpnv0IsD88tetsTlFhxSsMwFn%2BIXpDwrV9qiTd8UgB8AvmvnC5NgJlJ7nRziTTIl%2ByjJrtENW%2Fex%2BBgn6TyexUs%2FutmOjquUtZ1zH8ergp7%2BR9L0rZAL%2FiaNq9QWkCd%2FE6X3%2FoREY3%2F6fZatyKkpZ%2B5xxL598IMgXM6yPwVNq8Qr9ZMZSfftEqoRnBzWhER%2BGj5Xt1I5aFA5xx7Nf9d%2B6ksY5jJYhEuFrAKQWecVbACkaaft4e30bUiioIWI%2B%2FdkTYUcSVTuPpDsflVSlQAphwIPD4ov8TJM40SmX97WKVm01is%2FXT7cfMt00bj1NQ%2F3dMrjf%2B5%2FVgiw576Lb7GIWfJaATi0dAHuDA%2Fw3xN%2FuQ5TGRqRT41PpczGf%2B0BYCDkagIDWMrRkKjU2rbyofXKX1b%2BFP57w4zm8aRU%2BBfTHNlLptAZTvxWx5lrUH73rjlKbyX56eJiRi7yKfk12Td04lP2%2BjknC%2F7XxducJOII3ez83mvD%2B7n7E%2F5wyY%2Bk%2FJJeULt%2Btix%2BAnlKD7%2BPo%2B3zutZzsGe4ToUZXSRy44WjSzQC9bIxN5BjKt3CmO729ZQuTOUZGrPNCqkzfC9MWIRBkBnwBT71Ky6LL8qZUiP6cMFo1rWUw7f6XTD0GSbA60M0KtIgzRulT4dswyv7NoouFK7WpEWUYe6vyC9UHwekGPHXqzz%2B8xS%2Bsq2uUeIkTtN40YXayytr1J4vRZKQbhIbkAP4SH3MtBOKsC59YBVDTxA7lmdAWxeGBWBK4gVlWKzXeAF5DdNvO%2B%2F%2FYksZdvHp%2BrVYOfvwxj8s6eZ9yyaajssH8ist6PGB7cXZp8rVuyRi9hO2yI22k0UpDgxTgGaWLyY3ctvDZhKF63kLLzllC%2FkTejfq7AUEDbvGs16VZ4ElMK1tG9p4VmWMj6PaL8%2BGzLlis%2F%2F031ZxuEzXAjNvGfivnW%2FkzNwD5502PuhaKgF3TwH4JwzquicTl1dJvF5fTOdk%2Bv39pEewE%2BFVICQtq1FEIlwRkUCXAW%2FjA9hlC0Xgr%2BclEuzDg5%2FSTWbGoVtQIlkGlywByQzIKJ5%2B%2F30eLvPh2zDaZsuoacinxRQWPlbMyS0InhfF%2FNvisyWFXJmk68YcO6ACvAe2bDn60%2F23nQmFfN9BdfH6wMa2pIE5sxSkYXnCH8mlWnHVnoUcs2GhXIrUFsrorNyFI0ivFdOzMEgVZhnjV7Ouy3jJwN0NeRZD7f31KjHVCOILWa8ZCUGThYsKAWE%2BRZSQO5lNdUcHcF%2BUw8U9Bg6XY2mSCbiVU6%2FSV20bnB7DImUeL9PmFHv%2BXhrMvuqEErf%2Fdt1RWAUJCBjp0phOq3jCQJnnKiF%2BSrpBUGcUW1CdQMQA6sKglarsiU8ur71rm5eW8CROFVn6lU8sgKAMk6%2BaOAJwg5zDgbEuONAZs8RXugUhee7GFADXUMBVpqAGZl9M0SpZ1r%2FyuL1FyPOUKI8%2FNLEKMqHAKrqi0U6r2o6Bssofq6Cr9mhmFCQ4XvqsLKeb57UbfyDRJH7ZDT0w0i58IwCFyG8bd2y4HlSZ9aeSa0%2FBU4NTJXeELGAatugLOQZ2BIzzdduv4Qrs29YxswEukxjl%2FQiGpGbfzOnom6kXBjKR0yAgHsnfG7KcdhMRsiK7Kg3aogOuzch3Wxn5yTxeTDbrLrpUyqWHh7MkNQKC%2BSH4RUCX9eEeWNCtMJDYbesaI4EQVyWBNpvAhWe%2FdUKJGHKFIKq2rWvleQxn65BX37ptIXEZgt6W%2BRQb6OgqNQbqa43V7JSs5npPGYn6jeHBDCXpLA7naWoOeC7ywJoD10OjSs2Bh5tqDnpIoHmmnHh6SnIeWAPXXeC0c67ZK4%2FM1tjuKk4S5q%2FXc2sJeTJGynNrqK4WRGPErcZCXF0BKbe3rObRKN3HfsCoN96kRAJVWUyS%2F5v9AMr9J0iMIq8vnX5gZeMJwftKnkPykhctP4WvLSp%2FspyVn0znechRGX42quMnWBWWJVoV2iza8siOEuXJCfGcCvaqitMegNp8h4haq81OAR5qshnVLAQSzgo3XwAFctwJBqkKunjt3P0PXAUDzLobUhcY%2BuQFVCkv9sdudRvbw6oJzBE8lbkMilDuRwAWtIb1PTXgDEAP5KbxqejB24O%2Bkrjq0SZdfqTcjL%2BP0G0n4Yolx1%2F2u0FAWw2211tk8eh9f0gIu8s2JvRkzbzX9ZyQVLMFXVbH81yTKfhAyNWH3elCm8Uh%2FhZYMC6lvz0t%2FVKtcAjZIAv2B8aBB5FPyEhf6HSmCJJwJQHMZ3gtwvVaaS8ZWay2yjnYEQ7wm7piP96BEW2FfPO4mSyk5%2FTjjKH87FSf3piNKLEc2zGwcCbV0hUz5xGi4Wr3rE%2BTOfUXpKt6t53apguVEtgpQSglE9YmmQBUamGfTZ7iWFP52EhIvQ7F8wwAXRu5NnYRsqs2Hv3CsB0XAUQ1mwnE5TUXlXi9ZS1qHEf5lyT9yUTcqIlsJGgijWcgAY%2BYqGHOk5yJ%2BxDMiRzXwBbGwHRtx%2FJK67LkTstADrI85Dm2Z4q9CHRz5%2Flkq678aLqJfGmqKqAQven1AOq1Eqz6D1erwqCtLUzJa7nVsLP3g507sjNVtgaCHsKY%2FgM9F1VTBtAFhoepIqYuIsAuFqtndPPz%2BSQw%2F0zCtI2f728C5tiYUTzrVVlDr2pJQxvqU9bm6bJAd2RJErlYfdwsFn6iVLDWXRiveuIRWK7hCTyl1UxS2ToAmKfN%2FxwgWMtEARgNLV8M8iMxLUV3QTcXpmECvOfcRqcksoNMwaHmEfR3D1hLruAuuNZEckl7J5Ah%2F%2FWjMJDLkIRM40RlwE9imwF%2BhopjYAlmGdYouuEhR3qaBQg8FwEyOMsMm57hOcAD0MQQAVCtH2BcuBMEEWPAmu2yEtcTxyf3tHrNeFhh5lE4QIP5gZFSqeuKwoOibEcVR6JTcuQHKQEDOb%2BdrBbEPF1G8zbyZy3cnKIKlz2sI4pfLjZKE5p17hQSmpZw9BA5pkZnp7eMZl3IZTWz9fiRv55PYl%2BtnSI52CqrdKu5O0hfF10uphVJxpM8%2FaJLsdvOyZJSGJZXfXLJ2C5nfULD5HISP8s8i3SekPU8e7bRuw%2B06cC3kubXon8hVlEhrA%2BeVnltlZ01avvfaRdhvUCAD%2FFkmO0KjjJy97jvR26jykx1Ga1T06Fhp%2Btd%2By54uNBa7%2FTjA6NaP754RZZF%2F4dqA77tuOpOEM3Cz5ZSW0thqKjpntybBK5nmEKxJDscK9DivvYQ1AU1hFbVQCTxtu0h2OGEprW0%2B7AqM8ofi4mKDhfqGEillbO1a%2BRWTmtLxVLNrWWDF9Pc10%2FjHfaqHxJBVkf2QmbzWrrZC6jMRLj7CzYG3EToSMpn%2FR8q0Y%2BChY8mf17Q3oOukjQaqmqirt1fbWf%2FOtpJXGWsnANyviTeR3CvLXUf1Rv8SOrGVaqsdQpqS94YNiyknb6VFsTuDzx%2FMPpuS6f4dHRqW0JiV2zQ3r4Jd8NC2ulUaW0o%2Fkx0qlsO9%2BcR18WnV3s2VmdR7NrNa2mncqUlk2dP5QNyJT3lnuQBUtwUCgPE1qKtrQ3csJBu%2Bub7oYa%2BrXOn725S%2FLCE0BlIccurFaDBrva03biUdhqHKml8f8LyR8ix0BPYsXZ4CRgmRCps97JC8RRs4SChJtDC3ZjC9RoW0s4SSCFLNBUc%2FuAJie1k7uUG3brllJEaV6D9zraTWKHbt%2B3E2wYoYqL9xtMgawQNiIUeqzZsoNCTPdbVO4DCNdSTfqCqqY60YiGRVlCTOPusxNLxgUSDeIjCX2RdjB39mBtUTfE6sMdmIIAfyvxUIEiec8P3gWtdnmIuz8Xoq8Hv%2BLChs0ZA8pw6AQHEH7igv9YXtaocHCgCv8XKWECQQwILAF71oQGAVp1PhgsAumQ2D%2FWskp0u0124QvLMDqGdml3lCih2wVAIyjk%2F4%2BhmGaiSSxYyeHqkzG5iwwJV6aSvnQV%2FGslZ4tBROrVQD8JTpjDUtf%2FWHhdm8PuvUT%2FjKgdoo3%2BrlZvwyR8jW1pHZUmmvjabwGrlM3xyRCgktTpZfY9ysFo5EZ8cEhf21oPK6v0w0od5RrztegYWcNJ22slq5Xn0j9MZPI7ZcizDrdoA0NLmIlqtvJEfDCWzDcQMkj6U7Fa2si6UmFIxbQgDAQ06%2FpS9ZGoIX4NbU2o7X%2BuyDKAlHmS39SECh8M3NzawOB%2FIBdxepMYwY6MeRVzZ%2B0Y%2FTANycs4OpvL8WQETP7qjAaYBeT7YvPTYKYr3tdBemOC1g%2BUw6dJD4uEVfcw0JGfovIw6KJb8ikc7FaI0JBdpqC6r5VUt7DJprgGPAblCYHwJbmBn2Waa%2BOaSbsZ4lvhBSLZXFSHX3kQeFI%2FZaWSnVmmC%2FoXeNXRvHVOJ0NNlkDtVHrN5FZOGrlKtmhfXcwkysNTnFxpyCdckIlnjte3jcVm3oQ6QSJ5EVKYb%2BSqi6a3PXMAdS2AGAUqWff6VEPa06UW8DNM4YbVgnRhFhkq1dTDCVVSsDqjQj0kcp7tVqnTv5l%2FigLAZ%2Fwc%3D%3C%2Fdiagram%3E%3C%2Fmxfile%3E> 

**Supporting documents:**
- Diagram (PDF export): [docs/business_process/business_process_diagram.pdf](docs/business_process/business_process_diagram.pdf)
- One-page explanation: [docs/business_process/business_process_explanation.pdf](docs/business_process/business_process_explanation.pdf)
- Process definition, actors and data activities: [docs/business_process/process_definition_actors_data_activities.pdf](docs/business_process/process_definition_actors_data_activities.pdf)

