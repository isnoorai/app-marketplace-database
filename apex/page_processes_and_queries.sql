-- PROCESSING
-- Switch Active Mode
BEGIN
    -- 1. SEARCH button
    IF :REQUEST = 'SEARCH' THEN
        :P2_ACTIVE_MODE := 'SEARCH';

    -- 2. INSERT button
    ELSIF :REQUEST = 'INSERT' THEN
        :P2_ACTIVE_MODE := 'INSERT';

    -- 3. DELETE button
    ELSIF :REQUEST = 'DELETE' THEN
        :P2_ACTIVE_MODE := 'DELETE';
    END IF;
END;

-- Process - Insert Record
BEGIN
    -- 1. APPLICATIONS
    IF :P2_SELECTED_TABLE = 'applications' THEN
        INSERT INTO applications (app_name, developer_id, category_id, release_date, payment_type_id)
        VALUES (:P2_APP_NAME, :P2_DEVELOPER_ID, :P2_CATEGORY_ID, :P2_RELEASE_DATE, :P2_PAYMENT_TYPE_ID);

    -- 2. CATEGORY
    ELSIF :P2_SELECTED_TABLE = 'category' THEN
        INSERT INTO category (category_name)
        VALUES (:P2_CATEGORY_NAME);

    -- 3. DEVELOPERS
    ELSIF :P2_SELECTED_TABLE = 'developers' THEN
        INSERT INTO developers (name, location_id, email, founded_date, website)
        VALUES (:P2_DEV_NAME, :P2_DEV_LOCATION_ID, :P2_DEV_EMAIL, :P2_DEV_FOUNDED, :P2_DEV_WEBSITE);

    -- 4. DOWNLOADS
    ELSIF :P2_SELECTED_TABLE = 'downloads' THEN
        INSERT INTO downloads (user_id, app_id, download_date, version)
        VALUES (:P2_DL_USER_ID, :P2_DL_APP_ID, :P2_DL_DATE, :P2_DL_VERSION);

    -- 5. LOCATION
    ELSIF :P2_SELECTED_TABLE = 'location' THEN
        INSERT INTO location (country, city)
        VALUES (:P2_LOC_COUNTRY, :P2_LOC_CITY);

    -- 6. PAYMENT_TYPE
    ELSIF :P2_SELECTED_TABLE = 'payment_type' THEN
        INSERT INTO payment_type (payment_type_name, description)
        VALUES (:P2_PAY_NAME, :P2_PAY_DESC);

    -- 7. PLATFORMS
    ELSIF :P2_SELECTED_TABLE = 'platforms' THEN
        INSERT INTO platforms (platform_name, company, release_year)
        VALUES (:P2_PLAT_NAME, :P2_PLAT_COMPANY, :P2_PLAT_YEAR);

    -- 8. REVIEWS
    ELSIF :P2_SELECTED_TABLE = 'reviews' THEN
        INSERT INTO reviews (app_id, user_id, rating_id, review_text, review_date)
        VALUES (:P2_REV_APP_ID, :P2_REV_USER_ID, :P2_REV_RATING_ID, :P2_REV_TEXT, :P2_REV_DATE);

    -- 9. TAGS
    ELSIF :P2_SELECTED_TABLE = 'tags' THEN
        INSERT INTO tags (tag_name)
        VALUES (:P2_TAG_NAME);

    -- 10. USERS
    ELSIF :P2_SELECTED_TABLE = 'users' THEN
        INSERT INTO users (
            username, 
            first_name, 
            last_name, 
            email, 
            location_id, 
            join_date, 
            birth_date
        )
        VALUES (
            :P2_USER_USERNAME, 
            :P2_USER_FIRST_NAME, 
            :P2_USER_LAST_NAME, 
            :P2_USER_EMAIL, 
            :P2_USER_LOCATION_ID, 
            :P2_USER_JOIN_DATE, 
            :P2_USER_BIRTH_DATE
        );
    
    END IF;

    -- Success Message
    apex_application.g_print_success_message := 'Record inserted into ' || UPPER(:P2_SELECTED_TABLE);

    -- EXCEPTION HANDLING (ERROR MESSAGES)
EXCEPTION
    -- 1. DUPLICATE ERRORS (UNIQUE CONSTRAINTS)
    WHEN DUP_VAL_ON_INDEX THEN
        -- USERS
        IF INSTR(SQLERRM, 'USERS_USERNAME_UQ') > 0 THEN
            apex_error.add_error(p_message => 'Error: This Username is already taken.', p_display_location => apex_error.c_inline_in_notification);
        ELSIF INSTR(SQLERRM, 'USERS_EMAIL_UQ') > 0 THEN
            apex_error.add_error(p_message => 'Error: This Email is already registered.', p_display_location => apex_error.c_inline_in_notification);
        
        -- DEVELOPERS
        ELSIF INSTR(SQLERRM, 'DEVELOPERS_EMAIL_UQ') > 0 THEN
            apex_error.add_error(p_message => 'Error: This Developer Email is already registered.', p_display_location => apex_error.c_inline_in_notification);

        -- CATEGORY / TAGS / PLATFORMS
        ELSIF INSTR(SQLERRM, 'UNIQUE_CATEGORY_NAME') > 0 THEN
            apex_error.add_error(p_message => 'Error: This Category already exists.', p_display_location => apex_error.c_inline_in_notification);
        ELSIF INSTR(SQLERRM, 'UNIQUE_TAG_NAME') > 0 THEN
            apex_error.add_error(p_message => 'Error: This Tag already exists.', p_display_location => apex_error.c_inline_in_notification);
        ELSIF INSTR(SQLERRM, 'UNIQUE_PLATFORM_NAME') > 0 THEN
            apex_error.add_error(p_message => 'Error: This Platform already exists.', p_display_location => apex_error.c_inline_in_notification);

        -- LOCATION
        ELSIF INSTR(SQLERRM, 'UNIQUE_LOCATION') > 0 THEN
            apex_error.add_error(p_message => 'Error: This Country/City pair already exists.', p_display_location => apex_error.c_inline_in_notification);

        -- DOWNLOADS
        ELSIF INSTR(SQLERRM, 'UNIQUE_DOWNLOAD_VERSION') > 0 THEN
            apex_error.add_error(p_message => 'Error: You have already downloaded this specific version of the app.', p_display_location => apex_error.c_inline_in_notification);

        -- REVIEWS
        ELSIF INSTR(SQLERRM, 'UNIQUE_REVIEW_PER_USER') > 0 THEN
            apex_error.add_error(p_message => 'Error: You have already reviewed this app. Only one review per app is allowed.', p_display_location => apex_error.c_inline_in_notification);
        
        -- Fallback
        ELSE
            apex_error.add_error(p_message => 'Error: Duplicate record found.', p_display_location => apex_error.c_inline_in_notification);
        END IF;

    -- 2. ALL OTHER ERRORS
    WHEN OTHERS THEN
        
        -- A) CHECK CONSTRAINTS (ORA-02290)
        IF SQLCODE = -2290 THEN
            IF INSTR(SQLERRM, 'CHECK_USER_EMAIL_FORMAT') > 0 THEN
                apex_error.add_error(p_message => 'Error: Invalid Email! It must contain "@".', p_display_location => apex_error.c_inline_in_notification);
            ELSIF INSTR(SQLERRM, 'CHECK_WEBSITE_FORMAT') > 0 THEN
                apex_error.add_error(p_message => 'Error: Invalid Website! Must start with "http" or "www.".', p_display_location => apex_error.c_inline_in_notification);
            ELSIF INSTR(SQLERRM, 'CHECK_JOIN_AFTER_BIRTH') > 0 THEN
                apex_error.add_error(p_message => 'Error: Join date cannot be earlier than Birth date.', p_display_location => apex_error.c_inline_in_notification);
            ELSIF INSTR(SQLERRM, 'CHECK_REVIEW_LENGTH') > 0 THEN
                apex_error.add_error(p_message => 'Error: Review is too short. Please write at least 5 characters.', p_display_location => apex_error.c_inline_in_notification);
            ELSE
                apex_error.add_error(p_message => 'Error: Data validation failed (Check Constraint).', p_display_location => apex_error.c_inline_in_notification);
            END IF;

        -- B) TRIGGER ERRORS (Dates)
        ELSIF SQLCODE BETWEEN -20999 AND -20000 THEN
            IF INSTR(SQLERRM, 'CHECK_BIRTH_DATE_PAST') > 0 THEN
                apex_error.add_error(p_message => 'Error: Birth date must be in the past!', p_display_location => apex_error.c_inline_in_notification);
            ELSIF INSTR(SQLERRM, 'CHECK_DEV_FOUNDED_PAST') > 0 THEN
                apex_error.add_error(p_message => 'Error: Founded date must be in the past!', p_display_location => apex_error.c_inline_in_notification);
            ELSE
                apex_error.add_error(p_message => SQLERRM, p_display_location => apex_error.c_inline_in_notification);
            END IF;

        -- C) FOREIGN KEY ERRORS
        ELSIF SQLCODE = -2291 THEN
             apex_error.add_error(p_message => 'Error: Invalid Reference (ID not found in parent table).', p_display_location => apex_error.c_inline_in_notification);

        -- D) NULL VALUE ERRORS
        ELSIF SQLCODE = -1400 OR SQLCODE = -1407 THEN
             apex_error.add_error(p_message => 'Error: Required fields are missing. Please fill in all mandatory fields.', p_display_location => apex_error.c_inline_in_notification);

        -- E) UNKNOWN ERRORS
        ELSE
            apex_error.add_error(p_message => SQLERRM, p_display_location => apex_error.c_inline_in_notification);
        END IF;
END;

-- Process - Delete Record
BEGIN
    -- 1. APPLICATIONS
    IF :P2_SELECTED_TABLE = 'applications' THEN
        DELETE FROM applications WHERE app_id = :P2_DELETE_ID;

    -- 2. CATEGORY
    ELSIF :P2_SELECTED_TABLE = 'category' THEN
        DELETE FROM category WHERE category_id = :P2_DELETE_ID;

    -- 3. DEVELOPERS
    ELSIF :P2_SELECTED_TABLE = 'developers' THEN
        DELETE FROM developers WHERE developer_id = :P2_DELETE_ID;

    -- 4. DOWNLOADS
    ELSIF :P2_SELECTED_TABLE = 'downloads' THEN
        DELETE FROM downloads WHERE download_id = :P2_DELETE_ID;

    -- 5. LOCATION
    ELSIF :P2_SELECTED_TABLE = 'location' THEN
        DELETE FROM location WHERE location_id = :P2_DELETE_ID;

    -- 6. PAYMENT_TYPE
    ELSIF :P2_SELECTED_TABLE = 'payment_type' THEN
        DELETE FROM payment_type WHERE payment_type_id = :P2_DELETE_ID;

    -- 7. PLATFORMS
    ELSIF :P2_SELECTED_TABLE = 'platforms' THEN
        DELETE FROM platforms WHERE platform_id = :P2_DELETE_ID;

    -- 8. REVIEWS
    ELSIF :P2_SELECTED_TABLE = 'reviews' THEN
        DELETE FROM reviews WHERE review_id = :P2_DELETE_ID;

    -- 9. TAGS
    ELSIF :P2_SELECTED_TABLE = 'tags' THEN
        DELETE FROM tags WHERE tag_id = :P2_DELETE_ID;

    -- 10. USERS
    ELSIF :P2_SELECTED_TABLE = 'users' THEN
        DELETE FROM users WHERE user_id = :P2_DELETE_ID;

    END IF;

    IF SQL%ROWCOUNT = 0 THEN
        apex_error.add_error(p_message => 'No record found with ID ' || :P2_DELETE_ID, p_display_location => apex_error.c_inline_in_notification);
    ELSE
        apex_application.g_print_success_message := 'Deleted ID ' || :P2_DELETE_ID || ' from ' || UPPER(:P2_SELECTED_TABLE);
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        -- Handle Foreign Key errors (e.g. deleting a Category that has Apps)
        IF SQLCODE = -2292 THEN
             apex_error.add_error(p_message => 'Cannot delete: This record is used in other tables.', p_display_location => apex_error.c_inline_in_notification);
        ELSE
             apex_error.add_error(p_message => SQLERRM, p_display_location => apex_error.c_inline_in_notification);
        END IF;
END;

-- Process Search
:P2_ACTIVE_MODE := 'SEARCH';

-- Set Mode to INSERT [new]
:P2_ACTIVE_MODE := 'INSERT';


-------------------------------------------------

-- RENDERING
-- P2_SELECTED_TABLE
SELECT table_name as display_value, 
       lower(table_name) as return_value
FROM user_tables
WHERE table_name IN ('APPLICATIONS','USERS','REVIEWS','DEVELOPERS','CATEGORY','LOCATION','DOWNLOADS','PLATFORMS','TAGS','PAYMENT_TYPE')
ORDER BY table_name

-- Applications Results
SELECT app_id, 
       app_name, 
       category_id, 
       avg_rating  -- Calculated in your VIEW
FROM vw_applications_with_rating
WHERE (:P2_SEARCH_ID IS NULL OR app_id = :P2_SEARCH_ID)
  AND (:P2_SEARCH_KEYWORD IS NULL OR LOWER(app_name) LIKE '%' || LOWER(:P2_SEARCH_KEYWORD) || '%')

-- Category Results
SELECT category_id, category_name 
FROM category
WHERE (:P2_SEARCH_ID IS NULL OR category_id = :P2_SEARCH_ID)
AND (:P2_SEARCH_KEYWORD IS NULL OR LOWER(category_name) LIKE '%' || LOWER(:P2_SEARCH_KEYWORD) || '%')

-- Developers Result
SELECT developer_id, name, email, website
FROM developers
WHERE (:P2_SEARCH_ID IS NULL OR developer_id = :P2_SEARCH_ID)
AND (:P2_SEARCH_KEYWORD IS NULL OR LOWER(name) LIKE '%' || LOWER(:P2_SEARCH_KEYWORD) || '%')

-- Downloads Result
SELECT download_id, user_id, app_id, download_date, version
FROM downloads
WHERE (:P2_SEARCH_ID IS NULL OR download_id = :P2_SEARCH_ID)
AND (:P2_SEARCH_KEYWORD IS NULL OR LOWER(version) LIKE '%' || LOWER(:P2_SEARCH_KEYWORD) || '%')

-- Location Result
SELECT location_id, country, city
FROM location
WHERE (:P2_SEARCH_ID IS NULL OR location_id = :P2_SEARCH_ID)
AND (:P2_SEARCH_KEYWORD IS NULL OR LOWER(country) LIKE '%' || LOWER(:P2_SEARCH_KEYWORD) || '%' OR LOWER(city) LIKE '%' || LOWER(:P2_SEARCH_KEYWORD) || '%')

-- Payment Type Result
SELECT payment_type_id, payment_type_name, description
FROM payment_type
WHERE (:P2_SEARCH_ID IS NULL OR payment_type_id = :P2_SEARCH_ID)
AND (:P2_SEARCH_KEYWORD IS NULL OR LOWER(payment_type_name) LIKE '%' || LOWER(:P2_SEARCH_KEYWORD) || '%')

-- Platforms Result
SELECT platform_id, platform_name, company, release_year
FROM platforms
WHERE (:P2_SEARCH_ID IS NULL OR platform_id = :P2_SEARCH_ID)
AND (:P2_SEARCH_KEYWORD IS NULL OR LOWER(platform_name) LIKE '%' || LOWER(:P2_SEARCH_KEYWORD) || '%')

-- Reviews Results
SELECT r.review_id,
       r.review_text,
       r.user_id,
       (SELECT COUNT(*) FROM review_feedbacks f 
        WHERE f.review_id = r.review_id AND f.is_helpful = 1) as helpful_votes
FROM reviews r
WHERE (:P2_SEARCH_ID IS NULL OR r.review_id = :P2_SEARCH_ID)
  AND (:P2_SEARCH_KEYWORD IS NULL OR LOWER(r.review_text) LIKE '%' || LOWER(:P2_SEARCH_KEYWORD) || '%')

-- Tags Result
SELECT tag_id, tag_name
FROM tags
WHERE (:P2_SEARCH_ID IS NULL OR tag_id = :P2_SEARCH_ID)
AND (:P2_SEARCH_KEYWORD IS NULL OR LOWER(tag_name) LIKE '%' || LOWER(:P2_SEARCH_KEYWORD) || '%')

-- Users Result
SELECT user_id, username, email, join_date
FROM users
WHERE (:P2_SEARCH_ID IS NULL OR user_id = :P2_SEARCH_ID)
AND (:P2_SEARCH_KEYWORD IS NULL OR LOWER(username) LIKE '%' || LOWER(:P2_SEARCH_KEYWORD) || '%' OR LOWER(email) LIKE '%' || LOWER(:P2_SEARCH_KEYWORD) || '%')
