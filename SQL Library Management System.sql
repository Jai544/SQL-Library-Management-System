CREATE DATABASE liabrary_project;
use liabrary_project;
### Liabrary Project Management System

### Creating Branch Table

drop table if exists branch;
create table branch
	(
		branch_id varchar(10) primary key, 
        manager_id varchar(10),	
        branch_address varchar(55),	
        contact_no varchar(25)
);

### Creating employee table

drop table if exists employee;
create table employee
	(
		emp_id varchar(10) primary key, 
        emp_name varchar(25),	
        position varchar(15),	
        salary int,
        branch_id varchar(25)
);

### Creating book table

drop table if exists book;
create table book
	(
		isbn varchar(20) primary key,
        book_title varchar(75),
        category varchar(10),
        rental_price float,
        status varchar(15),
        author varchar(35),
        publisher varchar (55)

);


### Creating members table

drop table if exists members;
create table members
	(
		member_id varchar(10) primary key,
        member_name varchar(25),
        member_address varchar(75),
        reg_date date

);


### Creating issued_status table

drop table if exists issued_status;
create table issued_status
	(
		issued_id varchar(10) primary key,
        issued_member_id varchar(10),
        issued_book_name varchar(75),
        issued_date date,
        issued_book_isbn varchar(25),
        issued_emp_id varchar(10)       

);



### Creating return_status table

drop table if exists return_status;
create table return_status
	(
		return_id varchar(10) primary key,
        issued_id varchar(10),
        return_book_name varchar(75),
        return_date date,
        return_book_isbn varchar(25)
        
);



### Foreign Key

Alter table issued_status
add constraint fk_members 
foreign key (issued_member_id)
references members(member_id);


Alter table issued_status
add constraint fk_book 
foreign key (issued_book_isbn)
references book(isbn);

Alter table issued_status
add constraint fk_employee 
foreign key (issued_emp_id)
references employee(emp_id);

Alter table employee
add constraint fk_branch 
foreign key (branch_id)
references branch(branch_id);

Alter table return_status
add constraint fk_issued_status 
foreign key (issued_id)
references issued_status(issued_id);


select * from book;
select * from branch;
select * from employee;
select * from members;
select * from issued_status;
select * from return_status;


### Project Tasks

### Task 1. Create a New Book Record -- "978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.')"

insert into book(isbn, book_title, category, rental_price, status, author, publisher)
values ('978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.'); 

### Task 2: Update an Existing Member's Address

update members
set member_address = '125 Main St'
where member_id = 'C101';

### Delete a Record from the Issued Status Table -- Objective: Delete the record with issued_id = 'IS121' from the issued_status table.

Delete from issued_status where issued_id = 'IS121';


### Task 4: Retrieve All Books Issued by a Specific Employee -- Objective: Select all books issued by the employee with emp_id = 'E101'.

select * from issued_status where issued_emp_id = 'E101';

### Task 5: List Members Who Have Issued More Than One Book -- Objective: Use GROUP BY to find members who have issued more than one book.

select issued_emp_id, Count(issued_id) as count from issued_status group by 1 having count(issued_id) >1 order by count desc;


### Task 6: Create Summary Tables: Used CTAS to generate new tables based on query results - each book and total book_issued_cnt**


create table book_cnts
as
select b.isbn, b.book_title, Count(st.issued_id) as book_issued_count from book as b
join
issued_status as st 
on 
st.issued_book_isbn = b.isbn group by 1,2 order by book_issued_count desc;

select * from book_cnts;

### Task 7. Retrieve All Books in a Specific Category:

select * from book where category = 'Classic';


### Task 8: Find Total Rental Income by Category:

select category, sum(rental_price) as total_price, count(*) from book group by 1 order by total_price desc;

### Task 9: List Members Who Registered in the Last 180 Days:

insert into members(member_id, member_name, member_address, reg_date)
values 
('C122', 'sam', '145 Main St', '2025-11-01'),
('C123', 'Ram', '148 Main St', '2025-12-01');

select * from members where reg_date >= now() - interval 180 day;

### Task: 10 List Employees with Their Branch Manager's Name and their branch details:

select e1.*, b.branch_id, e2.emp_name as manager_name
from employee as e1
join
branch as b
on b.branch_id = e1.branch_id
join
employee as e2 
on b.manager_id = e2.emp_id;

### Task 11. Create a Table of Books with Rental Price Above a Certain Threshold 7 USD:

create table book_7
as
select * from book where rental_price > 7;


### Task 12: Retrieve the List of Books Not Yet Returned

select distinct issued_book_name 
from issued_status as ist
left join
return_status as rs
on ist.issued_id = rs.issued_id
where rs.return_id is null;


### Task 13: Identify Members with Overdue Books
### Write a query to identify members who have overdue books (assume a 30-day return period). Display the member's_id, member's name, book title, issue date, and days overdue.

select 
ist.issued_member_id, 
m.member_name, 
bk.book_title, 
ist.issued_date,
rs.return_date,
current_date() - ist.issued_date as over_due_days 
from issued_status as ist
join
members as m
	on m.member_id = ist.issued_member_id
join
book as bk
on bk.isbn = ist.issued_book_isbn
left join
return_status as rs
on rs.issued_id = ist.issued_id
where rs.return_date is null
and (current_date() - ist.issued_date) > 30
order by 1;


### Task 14: Update Book Status on Return
### Write a query to update the status of books in the books table to "Yes" when they are returned (based on entries in the return_status table).


select * from book where isbn = '978-0-451-52994-2';
update book
set status = 'no'
where isbn = '978-0-451-52994-2';
 
select * from return_status where issued_id = 'IS130';

insert into return_status(return_id, issued_id, return_date)
values
('RS125', 'IS130', current_date());

select * from return_status where issued_id = 'IS130';
 
update book
set status = 'Yes'
where isbn = '978-0-451-52994-2'; 

### Store Proceduers

/*
### create or replace PROCEDURE add_return_records(p_return_id varchar(10), p_issued_id varchar(10))
language plpgsql 
as $$

declare
	v_isbn varchar(50);
    v_book_name varchar(80);
    
begin

insert into return_status(return_id, issued_id, return_date)
values
(p_return_id, p_issued_id, current_date());

select 
	issued_book_isbn,
    book_title
    into
    v_isbn,
    v_book_name
from issued_status
where issued_id = issued_id;
 
update book
set status = 'Yes'
where isbn = v_isbn; 

raise notice 'Thank You for Returning the book: %', v_book_name;
end;
$$

Call add_return_records();


select version();

*/

DELIMITER $$

CREATE PROCEDURE add_return_record (
    IN p_return_id VARCHAR(10),
    IN p_issued_id VARCHAR(10)
)
BEGIN
    DECLARE v_isbn VARCHAR(50);
    DECLARE v_book_name VARCHAR(80);

    INSERT INTO return_status (return_id, issued_id, return_date)
    VALUES (p_return_id, p_issued_id, CURDATE());

    SELECT issued_book_isbn,
           issued_book_name
    INTO v_isbn,
         v_book_name
    FROM issued_status 
    WHERE issued_id = p_issued_id;

    UPDATE book
    SET status = 'Yes'
    WHERE isbn = v_isbn;

    -- MySQL way to show message
    SELECT CONCAT('Thank You for Returning the book: ', v_book_name) AS message;

END$$

DELIMITER ;

### Testing function

select * from issued_status where issued_book_isbn = '978-0-375-41398-8';
select * from return_status where issued_id = 'IS134';
select * from book where isbn = '978-0-375-41398-8';

call add_return_record('RS140', 'IS134');


### Task 15: Branch Performance Report
### Create a query that generates a performance report for each branch, showing the number of books issued, the number of books returned, and the total revenue generated from book rentals.

select * from branch;
select * from issued_status;
select * from employee;
select * from book;
select * from return_status;


create table branch_report
as
select b.branch_id, b.manager_id, sum(bk.rental_price) as total_revenue, count(ist.issued_id) as noofbooksissued, count(rs.return_id) as noofbookreturned
from issued_status as ist
join
employee as e
on e.emp_id = ist.issued_emp_id
join
branch as b
on e.branch_id = b.branch_id
left join 
return_status as rs
on rs.issued_id = ist.Issued_id
join 
book as bk
on ist.issued_book_isbn = bk.isbn
group by 1,2;

###Task 16: CTAS: Create a Table of Active Members
###Use the CREATE TABLE AS (CTAS) statement to create a new table active_members containing members who have issued at least one book in the last 2 months.

create table active_members
as
select * from members 
where member_id in (
select distinct issued_member_id from issued_status where issued_date >= current_date - interval 24 month);

select * from active_members;


### Task 17: Find Employees with the Most Book Issues Processed
### Write a query to find the top 3 employees who have processed the most book issues. Display the employee name, number of books processed, and their branch.

select e.emp_name, b.*, count(ist.issued_id) as noofbooks  
from issued_status as ist
join 
employee as e
on ist.issued_emp_id = e.emp_id
join
branch as b
on e.branch_id = b.branch_id
group by 1,2;

### Task 18: Stored Procedure Objective: 
### Create a stored procedure to manage the status of books in a library system. 
### Description: Write a stored procedure that updates the status of a book in the library based on its issuance. 
### The procedure should function as follows: The stored procedure should take the book_id as an input parameter. 
### The procedure should first check if the book is available (status = 'yes'). 
### If the book is available, it should be issued, and the status in the books table should be updated to 'no'. 
### If the book is not available (status = 'no'), the procedure should return an error message indicating that the book is currently not available.


select * from book;
select * from issued_status;

/* create procedure issue_book(p_issued_id varchar(10), p_issued_member_id varchar(30), p_issued_book_isbn varchar(30), p_issued_emp_id varchar(10))
language plpgsql
as $$
DECLARE
v_status varchar(10)
BEGIN
SELECT status into v_status from books where isbn = p_issued_book_isbn;

if v_status = 'yes' then
	insert into issued_status(issued_id, issued_member_id, issued_date, issued_book_isbn, issued_emp_id)
	values (p_issued_id, p_issued_member_id, p_issued_book_isbn, p_issued_emp_id);
	update book
		set status = 'no'
    where isbn = issued_book_isbn;
	raise notice 'Book records added sucessfuly for book isbn: %', p_issued_book_isbn;

else

	raise notice 'Sorry to inform the book you have requested is unavaiable book_isbn', p_issued_book_isbn;
end if;


END;
$$
*/

DELIMITER $$

CREATE PROCEDURE issued_books(
    IN p_issued_id VARCHAR(10),
    IN p_issued_member_id VARCHAR(30),
    IN p_issued_book_isbn VARCHAR(30),
    IN p_issued_emp_id VARCHAR(10)
)
BEGIN
    DECLARE v_status VARCHAR(10);

    SELECT status
    INTO v_status
    FROM book
    WHERE isbn = p_issued_book_isbn;

    IF v_status = 'yes' THEN
        INSERT INTO issued_status
        (issued_id, issued_member_id, issued_date, issued_book_isbn, issued_emp_id)
        VALUES
        (p_issued_id, p_issued_member_id, CURRENT_DATE,
         p_issued_book_isbn, p_issued_emp_id);

        UPDATE book
        SET status = 'no'
        WHERE isbn = p_issued_book_isbn;

        SELECT CONCAT(
            'Book record added successfully for ISBN: ',
            p_issued_book_isbn
        ) AS message;
    ELSE
        SELECT CONCAT(
            'Sorry, the requested book is unavailable. ISBN: ',
            p_issued_book_isbn
        ) AS message;
    END IF;
END$$

DELIMITER ;

select * from book;
### 978-0-06-025492-6 -- Yes
### 978-0-7432-7357-1 -- No
select * from issued_status;

call issued_books('IS156', 'C109',  '978-0-06-025492-6', 'E104');
call issued_books('IS158', 'C109',  '978-0-7432-7357-1', 'E104');

create table overduebook
as
select ist.issued_member_id, count(ist.issued_member_id) as issued_books, sum(b.rental_price)*0.5 as overdueprice from issued_status as ist
join
book as b
on ist.issued_book_isbn = b.isbn where ist.issued_member_id in (
select distinct issued_member_id from issued_status where issued_date >= current_date - interval 20 month)
group by 1;


select * from overduebook;