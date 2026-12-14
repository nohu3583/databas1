-- Part E: schema obtained from the database system
-- MySQL version: 8.0.46
-- Source: SELECT VERSION(), DATABASE(); SHOW FULL TABLES;
--         SHOW CREATE TABLE for each base table.
-- Schema only: no user or order data is exported.
-- Reference export; keep schema.sql as the handwritten creation script.
USE `group_project`;

CREATE TABLE `department` (
  `DepartmentID` int NOT NULL AUTO_INCREMENT,
  `Name` varchar(100) NOT NULL,
  `Description` text NOT NULL,
  `ShortDescription` varchar(255) NOT NULL,
  `ParentDepartmentID` int DEFAULT NULL,
  PRIMARY KEY (`DepartmentID`),
  UNIQUE KEY `Name` (`Name`),
  KEY `ParentDepartmentID` (`ParentDepartmentID`),
  CONSTRAINT `department_ibfk_1` FOREIGN KEY (`ParentDepartmentID`) REFERENCES `department` (`DepartmentID`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `keyword` (
  `KeywordID` int NOT NULL AUTO_INCREMENT,
  `Keyword` varchar(100) NOT NULL,
  PRIMARY KEY (`KeywordID`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `orderitem` (
  `OrderitemID` int NOT NULL AUTO_INCREMENT,
  `Quantity` int NOT NULL,
  `PriceAtPurchase` decimal(10,2) NOT NULL,
  `OrderID` int NOT NULL,
  `Product_ID` int NOT NULL,
  PRIMARY KEY (`OrderitemID`),
  KEY `OrderID` (`OrderID`),
  KEY `Product_ID` (`Product_ID`),
  CONSTRAINT `orderitem_ibfk_1` FOREIGN KEY (`OrderID`) REFERENCES `orders` (`OrderID`),
  CONSTRAINT `orderitem_ibfk_2` FOREIGN KEY (`Product_ID`) REFERENCES `product` (`Product_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `orders` (
  `OrderID` int NOT NULL AUTO_INCREMENT,
  `OrderDate` date NOT NULL,
  `TrackingNumber` varchar(100) DEFAULT NULL,
  `Status` varchar(50) NOT NULL,
  `PaymentReference` varchar(100) NOT NULL,
  `LastChanged` datetime NOT NULL,
  `UserID` int NOT NULL,
  PRIMARY KEY (`OrderID`),
  KEY `UserID` (`UserID`),
  KEY `idx_orders_orderdate` (`OrderDate`),
  CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`UserID`) REFERENCES `user` (`UserID`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `product` (
  `Product_ID` int NOT NULL AUTO_INCREMENT,
  `StockQuantity` int NOT NULL,
  `Title` varchar(100) NOT NULL,
  `Description` varchar(100) NOT NULL,
  `Short_Description` varchar(100) NOT NULL,
  `IsFeatured` tinyint(1) NOT NULL,
  `DiscountPercent` int NOT NULL DEFAULT '0',
  `VatPercent` int NOT NULL,
  `PriceExVat` decimal(10,2) NOT NULL,
  `CurrentRetailPrice` decimal(10,2) GENERATED ALWAYS AS (round(((`PriceExVat` * (1 + (`VatPercent` / 100.0))) * (1 - (`DiscountPercent` / 100.0))),2)) VIRTUAL,
  `DepartmentID` int NOT NULL,
  PRIMARY KEY (`Product_ID`),
  KEY `DepartmentID` (`DepartmentID`),
  CONSTRAINT `product_ibfk_1` FOREIGN KEY (`DepartmentID`) REFERENCES `department` (`DepartmentID`),
  CONSTRAINT `product_chk_1` CHECK ((`DiscountPercent` between 0 and 99)),
  CONSTRAINT `product_chk_2` CHECK ((`VatPercent` in (6,12,25)))
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `review` (
  `ReviewID` int NOT NULL AUTO_INCREMENT,
  `Rating` int NOT NULL,
  `ReviewText` varchar(100) DEFAULT NULL,
  `Product_ID` int NOT NULL,
  `UserID` int NOT NULL,
  PRIMARY KEY (`ReviewID`),
  KEY `UserID` (`UserID`),
  KEY `idx_review_product_rating` (`Product_ID`,`Rating`),
  CONSTRAINT `review_ibfk_1` FOREIGN KEY (`Product_ID`) REFERENCES `product` (`Product_ID`),
  CONSTRAINT `review_ibfk_2` FOREIGN KEY (`UserID`) REFERENCES `user` (`UserID`),
  CONSTRAINT `review_chk_1` CHECK ((`Rating` between 1 and 5))
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `taggedwith` (
  `Product_ID` int NOT NULL,
  `KeywordID` int NOT NULL,
  PRIMARY KEY (`Product_ID`,`KeywordID`),
  KEY `KeywordID` (`KeywordID`),
  CONSTRAINT `taggedwith_ibfk_1` FOREIGN KEY (`Product_ID`) REFERENCES `product` (`Product_ID`),
  CONSTRAINT `taggedwith_ibfk_2` FOREIGN KEY (`KeywordID`) REFERENCES `keyword` (`KeywordID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `user` (
  `UserID` int NOT NULL AUTO_INCREMENT,
  `PersonalNumber` varchar(20) NOT NULL,
  `NewsletterConsent` tinyint(1) NOT NULL,
  `Phone_Number` varchar(100) NOT NULL,
  `Email` varchar(100) NOT NULL,
  `Adress` varchar(100) NOT NULL,
  `Password` varchar(255) NOT NULL,
  `Name` varchar(100) NOT NULL,
  PRIMARY KEY (`UserID`),
  UNIQUE KEY `PersonalNumber` (`PersonalNumber`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
