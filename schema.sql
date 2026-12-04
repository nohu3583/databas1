
CREATE DATABASE IF NOT EXISTS group_project;
USE group_project;


-- 1. DEPARTMENT

CREATE TABLE DEPARTMENT (
    DepartmentID INT NOT NULL AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Description TEXT NOT NULL,
    ShortDescription VARCHAR(255) NOT NULL,
    ParentDepartmentID INT NULL,
    PRIMARY KEY (DepartmentID),
    UNIQUE (Name),
    FOREIGN KEY (ParentDepartmentID)
        REFERENCES DEPARTMENT(DepartmentID)
);

-- 2. PRODUCT

CREATE TABLE PRODUCT (
    Product_ID INT NOT NULL AUTO_INCREMENT,
    StockQuantity INT NOT NULL,
    Title VARCHAR(100) NOT NULL,
    Description VARCHAR(100) NOT NULL,
    Short_Description VARCHAR(100) NOT NULL,
    IsFeatured BOOLEAN NOT NULL,
    DiscountPercent INT NOT NULL DEFAULT 0,
    VatPercent INT NOT NULL,
    PriceExVat DECIMAL(10,2) NOT NULL,
    CurrentRetailPrice DECIMAL(10,2)
        GENERATED ALWAYS AS (
            ROUND(
                PriceExVat
                * (1 + VatPercent / 100.0)
                * (1 - DiscountPercent / 100.0),
                2
            )
        ) VIRTUAL,
    CHECK (DiscountPercent BETWEEN 0 AND 99),
    CHECK (VatPercent IN (6, 12, 25)),
    DepartmentID INT NOT NULL,

    PRIMARY KEY (Product_ID),

    FOREIGN KEY (DepartmentID)
        REFERENCES DEPARTMENT(DepartmentID)
);

-- 3. USER

CREATE TABLE USER (
    UserID INT NOT NULL AUTO_INCREMENT,
    PersonalNumber VARCHAR(20) NOT NULL,
    NewsletterConsent BOOLEAN NOT NULL,
    Phone_Number VARCHAR(100) NOT NULL,
    Email VARCHAR(100) NOT NULL,
    Adress VARCHAR(100) NOT NULL,
    Password VARCHAR(255) NOT NULL,
    Name VARCHAR(100) NOT NULL,

    PRIMARY KEY (UserID),
    UNIQUE (PersonalNumber)
);

-- 4. REVIEW

CREATE TABLE REVIEW (
    ReviewID INT NOT NULL AUTO_INCREMENT,
    Rating INT NOT NULL CHECK (Rating BETWEEN 1 AND 5),
    ReviewText VARCHAR(100),
    Product_ID INT NOT NULL,
    UserID INT NOT NULL,

    PRIMARY KEY (ReviewID),

    FOREIGN KEY (Product_ID)
        REFERENCES PRODUCT(Product_ID),

    FOREIGN KEY (UserID)
        REFERENCES USER(UserID)
);

-- 5. ORDERS

CREATE TABLE ORDERS (
    OrderID INT NOT NULL AUTO_INCREMENT,
    OrderDate DATE NOT NULL,
    TrackingNumber VARCHAR(100),
    Status VARCHAR(50) NOT NULL,
    PaymentReference VARCHAR(100) NOT NULL,
    LastChanged DATETIME NOT NULL,
    UserID INT NOT NULL,

    PRIMARY KEY (OrderID),

    FOREIGN KEY (UserID)
        REFERENCES USER(UserID)
);

-- 6. KEYWORD

CREATE TABLE KEYWORD (
    KeywordID INT NOT NULL AUTO_INCREMENT,
    Keyword VARCHAR(100) NOT NULL,

    PRIMARY KEY (KeywordID)
);

-- 7. ORDERITEM

CREATE TABLE ORDERITEM (
    OrderitemID INT NOT NULL AUTO_INCREMENT,
    Quantity INT NOT NULL,
    PriceAtPurchase DECIMAL(10,2) NOT NULL,
    OrderID INT NOT NULL,
    Product_ID INT NOT NULL,

    PRIMARY KEY (OrderitemID),

    FOREIGN KEY (OrderID)
        REFERENCES ORDERS(OrderID),

    FOREIGN KEY (Product_ID)
        REFERENCES PRODUCT(Product_ID)
);

-- 8. TAGGEDWITH

CREATE TABLE TAGGEDWITH (
    Product_ID INT NOT NULL,
    KeywordID INT NOT NULL,

    PRIMARY KEY (Product_ID, KeywordID),

    FOREIGN KEY (Product_ID)
        REFERENCES PRODUCT(Product_ID),

    FOREIGN KEY (KeywordID)
        REFERENCES KEYWORD(KeywordID)
);

-- Indices
CREATE INDEX idx_orders_orderdate
    ON ORDERS (OrderDate);

CREATE INDEX idx_review_product_rating
    ON REVIEW (Product_ID, Rating);