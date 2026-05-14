create database logistics;
use logistics;


create table Shippers(
	DriverID int auto_increment primary key,
    FullName varchar(20) not null,
    PhoneNumber int unique,
    LicenseType varchar(20),
    Rating decimal(10,1) default(5.0)
);

create table Vehicle_Details(
	VehicleID int primary key,
    DriverID int,
    foreign key (DriverID) references Shippers(DriverID),
    LicensePlate varchar(20) unique,
    VehicleType varchar(20),
    MaxPayload int check(MaxPayload > 0)
);

create table Shipments(
	ShipmentID int primary key,
    ProductName varchar(30),
    ActualWeight float check(ActualWeight > 0),
    ShipmentValue int,
    ShipmentStatus varchar(30)
);

create table Delivery_Orders(
	OrderID int primary key,
    ShipmentID int,
    foreign key (ShipmentID) references Shipments(ShipmentID),
    DriverID int,
    foreign key (DriverID) references Shippers(DriverID),
    VehicleID int,
    foreign key (VehicleID) references Vehicle_Details(VehicleID),
    AssignedTime datetime default(current_timestamp()),
    ShippingFee int,
    OrederStatus varchar(30)
);

create table Delivery_Log(
	LogID int auto_increment primary key,
    OrderID int,
    foreign key (OrderID) references Delivery_Orders(OrderID),
    CurrentLocation varchar(50),
    LogTime datetime default(current_timestamp()),
    Note text
);

insert into Shippers
values
(1, 'Nguyen Van An', 0901234567, 'C', 4.8),
(2, 'Tran Thi Binh', 0912345678, 'A2', 5.0),
(3, 'Le Hoang Nam', 0983456789, 'FC', 4.2),
(4, 'Pham Minh Duc', 0354567890, 'B2', 4.9),
(5, 'Hoang Quoc Viet', 0775678901, 'C', 4.8);

insert into Vehicle_Details
values
(101, 1, '29C-123.45', 'Truck', 3500),
(102, 2, '59A-888.88', 'Motorbike', 500),
(103, 3, '15R-999.99', 'Container', 32000),
(104, 4, '30F-111.22', 'Truck', 1500),
(105, 5, '43C-444.55', 'Truck', 5000);

insert into Shipments
values
( 5001, 'Smart TV Samsung 55 inch', 25.5,15000000 , 'In Transit'),
( 5002, 'Laptop Dell XPS', 2.0, 35000000, 'Delivered'),
( 5003, 'Máy nén khí công nghiệp', 450.0, 120000000, 'In Transit'),
( 5004, 'Thùng trái cây nhập khẩu', 115.0,2500000 , 'Returned'),
( 5005, 'Máy giặt LG Inverter', 70.0, 9500000, 'In Transit');

insert into Delivery_Orders
values
( 9001, 5001, 1, 101, '2024-05-20 08:00:00', 2000000, 'Processing'),
( 9002, 5002, 2, 102, '2024-05-20 09:30:00', 3500000, 'Finished'),
( 9003, 5003, 3, 103, '2024-05-20 10:15:00', 2500000, 'Processing'),
( 9004, 5004, 5, 104, '2024-05-21 07:00:00', 1500000, 'Finished'),
( 9005, 5005, 4, 105, '2024-05-21 08:45:00', 2500000, 'Pending');

insert into Delivery_log
values
( 1, 9001, 'Kho tổng (Hà Nội)', '2024-05-20 08:15:00', 'Rời kho'),
( 2, 9001, 'Trạm thu phí Phủ Lý', '2024-05-20 10:00:00', 'Đang giao'),
( 3, 9002, 'Quận 1, TP.HCM', '2024-05-20 10:30:00', 'Đã đến điểm đích'),
( 4, 9003, 'Cảng Hải Phòng', '2024-05-21 11:00:00', 'Rời kho'),
( 5, 9004, 'Kho hoàn hàng (Đà Nẵng)', '2024-05-21 14:00:00', 'Đã nhập kho trả hàng');

-- update
update Delivery_Orders
set ShippingFee = ShippingFee + ShippingFee * (10/100)
where OrederStatus = 'Finished';

-- delete
delete from Delivery_Log
where LogTime < '2024-05-21 00:00:00';

select * from Delivery_Log;

-- Phan 2
-- cau 1
select LicensePlate, VehicleType, MaxPayload from Vehicle_Details 
where MaxPayLoad > 5000 or VehicleType = 'Container';

-- cau 2 **
select FullName, PhoneNumber from Shippers
where Rating between 4.5 and 5.0 
and PhoneNumber like '090%';

-- cau3

select * from Shipments order by ShipmentValue desc limit 2 offset 2;

-- phan 3
-- cau 1
select FullName, d.ShipmentID, ProductName, ShippingFee, AssignedTime from Delivery_Orders d
left join Shippers s on d.DriverID = s.DriverID
join Shipments ss on ss.ShipmentID = d.ShipmentID;

-- cau 2

select FullName, sum(ShippingFee) as TotalFee from Delivery_Orders d
join Shippers s on s.DriverID = d.DriverID
group by d.DriverID
having TotalFee> 3000000;

-- cau 3

select * from Shippers 
where Rating = (select Rating from Shippers order by Rating desc limit 1);

-- phan 4
-- cau 1

create index idx_shipment_status_value on Shipments(ShipmentValue, ShipmentStatus);

-- cau 2

create view vw_driver_performance as
select FullName, count(d.DriverID), sum(ShippingFee) as TotalFee from Delivery_Orders d
join Shippers s on s.DriverID = d.DriverID
group by d.DriverID;

select * from vw_driver_performance;

-- phan 5

-- cau 1

delimiter //
create trigger trg_after_delivery_finish 
after update
on delivery_orders
for each row
begin
if NEW.OrederStatus = 'Finished'
then
insert into Delivery_Log(OrderID, CurrentLocation, LogTime, Note)
values
(new.orderID,  'Destination Point', current_timestamp(), 'Delivery Completed Successfully');
end if;
end //
 delimiter ;
 
 -- cau 2
 delimiter //
create trigger trg_update_driver_rating  
after update
on delivery_orders
for each row
begin
if NEW.OrederStatus = 'Finished'
then
update Shippers
set Rating = Rating + 0.1
where DriverID = new.DriverID;
end if;
end //
 delimiter ;

-- test 
 select * from delivery_orders;
 
 update delivery_orders
 set OrederStatus = 'Finished'
 where OrderID = 9001;

select * from Delivery_Log;

-- phan 6
-- cau 1
delimiter //
create procedure sp_check_payload_status(
	in v_orderID int,
	out payloadStatus varchar(20)
)
begin
declare v_max_payload int;
declare v_weight int;
select MaxPayLoad into v_max_payload from Vehicle_Details where ;

end //

delimiter ;