SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";
SET NAMES utf8mb4;

CREATE TABLE `Courses` (
  `CourseID` int(11) NOT NULL,
  `CourseName` varchar(100) NOT NULL,
  `Description` text DEFAULT NULL,
  `Level` varchar(50) DEFAULT NULL,
  `DurationWeeks` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

INSERT INTO `Courses` (`CourseID`, `CourseName`, `Description`, `Level`, `DurationWeeks`) VALUES
(1, 'Web Development', 'Learn HTML, CSS and website development.', 'Beginner', 6),
(2, 'Business Studies', 'Learn business principles and management.', 'Intermediate', 8),
(3, 'Computer Science', 'Learn programming and computer fundamentals.', 'Beginner', 10);

CREATE TABLE `Resources` (
  `ResourceID` int(11) NOT NULL,
  `ResourceTitle` varchar(100) NOT NULL,
  `Description` text DEFAULT NULL,
  `ResourceType` varchar(50) DEFAULT NULL,
  `CourseID` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

INSERT INTO `Resources` (`ResourceID`, `ResourceTitle`, `Description`, `ResourceType`, `CourseID`) VALUES
(1, 'HTML Basics', 'Introduction to HTML and webpage structure.', 'Study Notes', 1),
(2, 'CSS Styling', 'Learn how to style webpages using CSS.', 'Tutorial', 1),
(3, 'Business Management', 'Introduction to business management.', 'Study Notes', 2),
(4, 'Marketing Fundamentals', 'Learn basic marketing principles.', 'Online Books', 2),
(5, 'Programming Basics', 'Introduction to programming concepts.', 'Practice Exercises', 3),
(6, 'Database Introduction', 'Learn database fundamentals.', 'Tutorial', 3),
(7, 'General Study Guide', 'General learning and revision materials.', 'Revision Guides', NULL);

ALTER TABLE `Courses`
  ADD PRIMARY KEY (`CourseID`);

ALTER TABLE `Resources`
  ADD PRIMARY KEY (`ResourceID`),
  ADD KEY `CourseID` (`CourseID`);

ALTER TABLE `Courses`
  MODIFY `CourseID` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

ALTER TABLE `Resources`
  MODIFY `ResourceID` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

DROP VIEW IF EXISTS `course_resources`;

CREATE ALGORITHM=UNDEFINED DEFINER=`np03cy4a250105`@`localhost` SQL SECURITY DEFINER VIEW `course_resources`  AS SELECT `Courses`.`CourseName` AS `CourseName`, `Resources`.`ResourceTitle` AS `ResourceTitle`, `Resources`.`ResourceType` AS `ResourceType` FROM (`Courses` left join `Resources` on(`Courses`.`CourseID` = `Resources`.`CourseID`)) ;

ALTER TABLE `Resources`
  ADD CONSTRAINT `Resources_ibfk_1` FOREIGN KEY (`CourseID`) REFERENCES `Courses` (`CourseID`) ON DELETE SET NULL ON UPDATE CASCADE;

COMMIT;

-- 6. Test
SELECT * FROM `course_resources` ORDER BY CourseName, ResourceTitle;

-- 5a. INNER JOIN
SELECT
  c.CourseName,
  r.ResourceTitle,
  r.ResourceType
FROM `Courses` c
INNER JOIN `Resources` r ON c.CourseID = r.CourseID
ORDER BY c.CourseName, r.ResourceTitle;

-- 5b. LEFT JOIN 
SELECT
  c.CourseName,
  r.ResourceTitle,
  r.ResourceType
FROM `Courses` c
LEFT JOIN `Resources` r ON c.CourseID = r.CourseID
ORDER BY c.CourseName, r.ResourceTitle;

-- 5b. LEFT JOIN from Resources side
SELECT
  r.ResourceTitle,
  c.CourseName
FROM `Resources` r
LEFT JOIN `Courses` c ON r.CourseID = c.CourseID
ORDER BY r.ResourceTitle;

-- 7. AGGREGATION + GROUP BY 
SELECT
  c.CourseID,
  c.CourseName,
  COUNT(r.ResourceID) AS TotalResources
FROM `Courses` c
LEFT JOIN `Resources` r ON c.CourseID = r.CourseID
GROUP BY c.CourseID, c.CourseName
ORDER BY c.CourseID;

--8. CTE(Common Table Expression) 
WITH ResourceCounts AS (
  SELECT CourseID, COUNT(*) AS ResourceCount
  FROM `Resources`
  WHERE CourseID IS NOT NULL
  GROUP BY CourseID
)
SELECT
  c.CourseName,
  rc.ResourceCount
FROM `Courses` c
INNER JOIN ResourceCounts rc ON c.CourseID = rc.CourseID
WHERE rc.ResourceCount > (SELECT AVG(ResourceCount) FROM ResourceCounts)
ORDER BY rc.ResourceCount DESC;