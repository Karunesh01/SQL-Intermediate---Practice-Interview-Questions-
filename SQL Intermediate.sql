-- SQL Practice Dataset

-- Create table command for employees table
CREATE TABLE EMP(
	emp_name varchar(20),
	salary int);

-- Create table command for department table
CREATE TABLE DEPT(
	emp_name varchar(20),
	dept varchar(20));

-- Inserting 10 records in employees table
INSERT INTO EMP (emp_name, salary) VALUES
('Amit', 55000),
('Neha', 72000),
('Ravi', 48000),
('Priya', 60000),
('Karan', 75000),
('Anjali', 82000),
('Vikram', 51000),
('Sonia', 67000),
('Manish', 45000),
('Deepa', 90000);

-- Inserting 10 records into department table
INSERT INTO DEPT (emp_name, dept) VALUES
('Amit', 'HR'),
('Neha', 'Finance'),
('Ravi', 'IT'),
('Priya', 'Marketing'),
('Karan', 'Finance'),
('Anjali', 'IT'),
('Vikram', 'Sales'),
('Sonia', 'Marketing'),
('Manish', 'HR'),
('Deepa', 'Sales');

-- Selecting all data from both tables
select * from emp
select * from dept

-- Employees having salary higher than department average 

select e.emp_name, e.salary, d.dept, t.avg_Sal from emp e
join dept d
on e.emp_name = d.emp_name
join (
	select d.dept, avg(e.salary) as avg_Sal from emp e
	join dept d
	on e.emp_name = d.emp_name
	group by d.dept) t 
	on d.dept = t.dept 
where e.salary > t.avg_Sal;

-- Find duplicate salaries across employees.

select salary, count(*) as total_count
from emp
group by salary
having count(*)> 1;

-- List department wise hightest paid employees

select e.emp_name, e.salary, d.dept, t.max_salary
from emp e
join dept d
on e.emp_name = d.emp_name 
join(
	select d.dept, max(salary) as max_salary
	from emp e
	join dept d
	on e.emp_name = d.emp_name
	group by d.dept
) t on d.dept = t.dept
where e.salary = t.max_salary;

-- Find departments where the average salary is greater than 60,000.

select d.dept, avg(e.salary) as avg_salary
from dept d
join emp e
on d.emp_name = e.emp_name
group by d.dept
having avg(e.salary) > 60000;

-- Show the top 2 highest paid employees in each department.

-- Approach 1 - with CTE
with cte as(
	select e.emp_name, d.dept, e.salary, 
	rank() over(partition by dept order by salary desc) as rk
	from emp e
	join dept d
	on e.emp_name = d.emp_name)
select emp_name, dept, salary 
from cte
where rk <= 2;

-- Approach 2 - with subquery
select emp_name, salary, dept
from (select e.emp_name, d.dept, e.salary, 
	rank() over(partition by dept order by salary desc) as rk
	from emp e
	join dept d
	on e.emp_name = d.emp_name) t
where rk <= 2;

-- Find employees who work in departments with more than 2 employees.

with CTE as(
	select dept, count(*) as employee_count
	from dept
	group by dept
	having count(*) > 1)
select e.emp_name, d.dept
from emp e
join dept d on e.emp_name = d.emp_name
join cte c on d.dept = c.dept;

-- Find employees who earn the minimum salary in their department.

-- Approach 1 - with CTE
with cte as(
	select e.emp_name, d.dept, e.salary, 
	rank() over(partition by dept order by salary asc) as rk
	from emp e
	join dept d
	on e.emp_name = d.emp_name)
select emp_name, dept, salary 
from cte
where rk = 1;

 -- Approach 2 - with Subquery
select e.emp_name, e.salary, d.dept
from emp e
join dept d on e.emp_name = d.emp_name
where e.salary = (
    select min(e2.salary)
    from emp e2
    join dept d2 on e2.emp_name = d2.emp_name
    where d2.dept = d.dept);

-- Find the department contribution percentage of each employee’s salary to total department salary.

select e.emp_name, d.dept, 
(100 * e.salary / sum(e.salary) over (partition by d.dept)) as contribution
from emp e
join dept d
on e.emp_name = d.emp_name;



