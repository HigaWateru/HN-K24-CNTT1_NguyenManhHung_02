drop database if exists hakathon02;
create database hakathon02;
use hakathon02;

drop table if exists Customers;
drop table if exists Insurance_Packages;
drop table if exists Policies;
drop table if exists Claims;
drop table if exists Claim_Processing_Log;

create table Customers(
	Customer_ID varchar(10) primary key,
    Full_Name varchar(100) not null,
    Phone_Number varchar(100) not null unique,
    Email varchar(100) not null unique,
    Join_Date datetime default current_timestamp
);

create table Insurance_Packages(
	Package_ID varchar(10) primary key,
    Package_Name varchar(255) not null,
    Max_Limit decimal(10,2) not null,
    Base_Premium decimal(10,2) not null
);

create table Policies(
	Policy_ID varchar(10) primary key,
    Customer_ID varchar(10) not null,
    Package_ID varchar(10) not null,
    Start_Date date not null,
    End_Date date not null,
    Status enum('Expired', 'Active', 'Cancelled'),
    foreign key(Customer_ID) references Customers(Customer_ID)
		on update cascade on delete cascade,
	foreign key(Package_ID) references Insurance_Packages(Package_ID)
		on update cascade on delete cascade
);

create table Claims(
	Claim_ID varchar(10) primary key,
    Policy_ID varchar(10) not null,
    Claim_Date date not null,
    Claim_Amount decimal(10,2) not null check(Claim_Amount > 0),
    Status enum('Approved', 'Pending', 'Rejected'),
    foreign key(Policy_ID) references Policies(Policy_ID)
		on update cascade on delete cascade
);

create table Claim_Processing_Log(
	Log_ID varchar(10) primary key,
    Claim_ID varchar(10) not null,
    Action_Detail varchar(255) not null,
    Recorded_At datetime,
    Processor varchar(100),
    foreign key(Claim_ID) references Claims(Claim_ID)
		on update cascade on delete cascade
);

insert into Customers(Customer_ID, Full_Name, Phone_Number, Email, Join_Date)
values
	('C001', 'Nguyen Hoang Long', '0901112223', 'long.nh@gmail.com', '2024-01-15'),
    ('C002', 'Tran Thi Kim Anh', '0988877766', 'anh.tk@yahoo.com', '2024-03-10'),
    ('C003', 'Le Hoang Nam', '0903334445', 'nam.lh@outlook.com', '2025-05-20'),
    ('C004', 'Pham Minh Duc', '0355556667', 'duc.pm@gmail.com', '2025-08-12'),
    ('C005', 'Hoang Thu Thao', '0779998881', 'thao.ht@gmail.com', '2026-01-01');
    
insert into Insurance_Packages(Package_ID, Package_Name, Max_Limit, Base_Premium)
values
	('PKG01', 'Bảo hiểm Sức khỏe Gold', 5000000, 50000),
    ('PKG02', 'Bảo hiểm Ô tô Liberty', 10000000, 150000),
    ('PKG03', 'Bảo hiểm Nhân thọ An Bình', 20000000, 250000),
    ('PKG04', 'Bảo hiểm Du lịch Quốc tế', 1000000, 10000),
    ('PKG05', 'Bảo hiểm Tai nạn 24/7', 2000000, 25000);
-- Giảm 2 số 0 để decimal(10,2) có thể hoạt động

insert into Policies(Policy_ID, Customer_ID, Package_ID, Start_Date, End_Date, Status)
values
	('POL101', 'C001', 'PKG01', '2024-01-15', '2025-01-15', 'Expired'),
    ('POL102', 'C002', 'PKG02', '2024-03-10', '2026-03-10', 'Active'),
    ('POL103', 'C003', 'PKG03', '2025-05-20', '2035-05-20', 'Active'),
    ('POL104', 'C004', 'PKG04', '2025-08-12', '2025-09-12', 'Expired'),
    ('POL105', 'C005', 'PKG01', '2026-01-01', '2027-01-01', 'Active');

insert into Claims(Claim_ID, Policy_ID, Claim_Date, Claim_Amount, Status)
values
	('CLM901', 'POL102', '2024-06-15', 120000, 'Approved'),
    ('CLM902', 'POL103', '2025-10-20', 500000, 'Pending'),
    ('CLM903', 'POL101', '2024-11-05', 55000, 'Approved'),
    ('CLM904', 'POL105', '2026-01-15', 20000, 'Rejected'),
    ('CLM905', 'POL102', '2025-02-10', 1200000, 'Approved');
    
insert into Claim_Processing_Log(Log_ID, Claim_ID, Action_Detail, Recorded_At, Processor)
values
	('L001', 'CLM901', 'Đã nhận hồ sơ hiện trường', '2024-06-15 09:00', 'Admin_01'),
    ('L002', 'CLM901', 'Chấp nhận bồi thường xe tai nạn', '2024-06-20 14:30', 'Admin_01'),
    ('L003', 'CLM902', 'Đang thẩm định hồ sơ bệnh án', '2025-10-21 10:00', 'Admin_02'),
    ('L004', 'CLM904', 'Từ chối do lỗi cố ý của khách hàng', '2026-01-16 16:00', 'Admin_03'),
    ('L005', 'CLM905', 'Đã thanh toán qua chuyển khoản', '2025-02-15 08:30', 'Accountant_01');
    
update Insurance_Packages set Base_Premium = Base_Premium + (Base_Premium * 0.15) 
	where Max_Limit > 5000000;
select * from Insurance_Packages;
delete from Claim_Processing_Log
	where Recorded_At < '2025-06-20';
select * from Claim_Processing_Log;

select * from Policies where Status = 'Active' and End_Date between '2026-01-01' and '2026-12-31';
select * from Customers where Full_Name like '%Hoàng%' and Join_Date > '2025-01-01';
select * from Claims order by Claim_Amount limit 3 offset 1;

select cu.Full_Name, ip.Package_Name, p.Start_Date, cl.Claim_Amount from Claims cl
join Policies p on p.Policy_ID = cl.Policy_ID
join Insurance_Packages ip on ip.Package_ID = p.Package_ID
join Customers cu on cu.Customer_ID = p.Customer_ID;
select cu.Full_Name, sum(Claim_Amount) as Total_Amount from Claims cl
join Policies p on p.Policy_ID = cl.Policy_ID
join Customers cu on cu.Customer_ID = p.Customer_ID
	where cl.Status = 'Approved' group by cu.Full_Name
having Total_Amount > 500000;
select ip.Package_Name, count(*) as Total_Sub from Policies p
join Insurance_Packages ip on ip.Package_ID = p.Package_ID
join Customers cu on cu.Customer_ID = p.Customer_ID group by ip.Package_Name;

create index idx_policy_status_date on Policies(Status);
create or replace view vw_customer_summary as 
	select cu.Full_Name, count(*) as Total_Policies, sum(Claim_Amount) as Total_Amount from Claims cl
    join Policies p on cl.Policy_ID = p.Policy_ID
    join Customers cu on cu.Customer_ID = p.Customer_ID group by cu.Full_Name;
select * from vw_customer_summary;

delimiter //
drop trigger if exists trg_block_delete_active_policy//
create trigger trg_block_delete_active_policy before delete on Policies for each row
begin
    if old.Status = 'Active' then
        signal sqlstate '45000'
        set message_text = 'Cannot delete';
    end if;
end//
delimiter ;


delimiter //
drop procedure if exists sp_check_claim_limit//
create procedure sp_check_claim_limit(in i_claim_id varchar(10), out o_message varchar(20))
begin
    declare v_claim_amount decimal(10,2);
    declare v_max_limit decimal(10,2);
    select cl.Claim_Amount, ip.Max_Limit into v_claim_amount, v_max_limit from Claims cl
    join Policies p on p.Policy_ID = cl.Policy_ID
    join Insurance_Packages ip on ip.Package_ID = p.Package_ID
		where cl.Claim_ID = i_claim_id limit 1;

    if v_claim_amount is null or v_max_limit is null then set o_message = 'Exceeded';
    elseif v_claim_amount > v_max_limit then set o_message = 'Exceeded';
    else set o_message = 'Valid';
    end if;
end//
delimiter ;
set @msg = '';
call sp_check_claim_limit('CLM905', @msg);
select @msg as message;

delimiter //
drop procedure if exists sp_cancel_policy//
create procedure sp_cancel_policy()


