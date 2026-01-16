DROP DATABASE IF EXISTS StudentManagement;
CREATE DATABASE StudentManagement;
USE StudentManagement;

-- =============================================
-- 1. TABLE STRUCTURE
-- =============================================

-- Table: Students
CREATE TABLE Students (
    StudentID CHAR(5) PRIMARY KEY,
    FullName VARCHAR(50) NOT NULL,
    TotalDebt DECIMAL(10,2) DEFAULT 0
);

-- Table: Subjects
CREATE TABLE Subjects (
    SubjectID CHAR(5) PRIMARY KEY,
    SubjectName VARCHAR(50) NOT NULL,
    Credits INT CHECK (Credits > 0)
);

-- Table: Grades
CREATE TABLE Grades (
    StudentID CHAR(5),
    SubjectID CHAR(5),
    Score DECIMAL(4,2) CHECK (Score BETWEEN 0 AND 10),
    PRIMARY KEY (StudentID, SubjectID),
    CONSTRAINT FK_Grades_Students FOREIGN KEY (StudentID) REFERENCES Students(StudentID),
    CONSTRAINT FK_Grades_Subjects FOREIGN KEY (SubjectID) REFERENCES Subjects(SubjectID)
);

-- Table: GradeLog
CREATE TABLE GradeLog (
    LogID INT PRIMARY KEY AUTO_INCREMENT,
    StudentID CHAR(5),
    OldScore DECIMAL(4,2),
    NewScore DECIMAL(4,2),
    ChangeDate DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- =============================================
-- 2. SEED DATA
-- =============================================

-- Insert Students
INSERT INTO Students (StudentID, FullName, TotalDebt) VALUES 
('SV01', 'Ho Khanh Linh', 5000000),
('SV03', 'Tran Thi Khanh Huyen', 0);

-- Insert Subjects
INSERT INTO Subjects (SubjectID, SubjectName, Credits) VALUES 
('SB01', 'Co so du lieu', 3),
('SB02', 'Lap trinh Java', 4),
('SB03', 'Lap trinh C', 3);

-- Insert Grades
INSERT INTO Grades (StudentID, SubjectID, Score) VALUES 
('SV01', 'SB01', 8.5), -- Passed
('SV03', 'SB02', 3.0); -- Failed
drop trigger tg_CheckScore;
-- B1
DELIMITER //
create trigger tg_CheckScore
before insert on Grades
for each row
begin
	if (new.Score < 0) then
		set new.score = 0;
	end if;
    if(new.Score > 10) then
		set new.score = 0;
	end if;
end //

insert into Grades(StudentID,SubjectID,Score) values
('SV01','SB03',7);
select * from grades

-- B2
DELIMITER //
create procedure add_student(p_StudentID char(5),p_FullName varchar(50))
begin
	DECLARE exit HANDLER FOR SQLEXCEPTION
	begin
		rollback;
				signal sqlstate '45000' set message_text = 'Lỗi khi thêm sinh viên.';
	end;
	start transaction;
    insert into students(StudentID,FullNameFullName,TotalDebt) values
    (p_StudentID,p_FullName);
    update students
    set TotalDebt = 5000000;
    commit;
end //
select * from students;
-- B3
DELIMITER //
create trigger tg_LogGradeUpdate
after update on Grades
for each row
begin
	insert into gradelog(StudentID,OldScore,NewScore,ChangeDate) values
    (new.StudentID,old.Score,new.Score,now());
end //

update Grades
set score = 8.0
where StudentID = 'SV01' and SubjectID = 'SB03';
select * from gradelog;

-- B4
DELIMITER //
create procedure sp_PayTuition(p_StudentID char(5))
begin
	start transaction;
    update students
    set TotalDebt = TotalDebt - 2000000
    where StudentID = p_StudentID;
    if(select TotalDebt from students where StudentID = p_StudentID < 0) then
		rollback;
	end if;
    commit;
end //
call sp_PayTuition('SV01');
select * from students;
-- B5
DELIMITER //
create trigger tg_PreventPassUpdate
before update on Grades
for each row
begin
	if(old.Score)>= 4.0 then 
		signal sqlstate '45000' set message_text = 'đã qua môn';
	end if;
end //
-- B6
DELIMITER //
create procedure sp_deletestudentgrade(in p_studentid char(5), in p_subjectid char(5))
begin
    start transaction;
    insert into gradelog (studentid, oldscore, newscore, changedate)
    select studentid, score, null, now()
    from grades
    where studentid = p_studentid and subjectid = p_subjectid;
    delete from grades
    where studentid = p_studentid and subjectid = p_subjectid;
    if row_count() = 0 then
        rollback;
        signal sqlstate '45000' 
        set message_text = 'không tìm thấy điểm của sinh viên cho môn học này';
    else
        commit;
    end if;
end //

call sp_deletestudentgrade('SV01','SB03');


