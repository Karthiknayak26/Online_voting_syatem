-- Demo schema for the Online Voting System.
-- No real people. The voter below is fake and exists so the demo login works.
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS admin;
CREATE TABLE admin (
  id int(255) NOT NULL AUTO_INCREMENT,
  name varchar(50) NOT NULL,
  email varchar(50) NOT NULL,
  password varchar(50) NOT NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- The admin login compares this password in plain text, so it has to stay readable.
INSERT INTO admin (id, name, email, password) VALUES
(1, 'Demo Admin', 'admin@example.com', 'demo1234');

DROP TABLE IF EXISTS can_position;
CREATE TABLE can_position (
  id int(255) NOT NULL AUTO_INCREMENT,
  position_name varchar(50) NOT NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO can_position (id, position_name) VALUES
(1, 'Chairman'),
(2, 'Secretary');

DROP TABLE IF EXISTS candidate;
CREATE TABLE candidate (
  id int(11) NOT NULL AUTO_INCREMENT,
  cname varchar(50) NOT NULL,
  symbol varchar(50) NOT NULL,
  symphoto varchar(50) NOT NULL,
  position varchar(50) NOT NULL,
  tvotes int(255) NOT NULL DEFAULT 0,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO candidate (id, cname, symbol, symphoto, position, tvotes) VALUES
(20, 'Mohan Sharma', 'Mobile', 'symbol/e3.png', 'Secretary', 0),
(21, 'Rohit Misra', 'Football', 'symbol/s2.png', 'Chairman', 0),
(22, 'Aniket Sharma', 'Camera', 'symbol/e4.png', 'Secretary', 0),
(23, 'Vivek Joshi', 'Helmet', 'symbol/a6.png', 'Chairman', 0),
(24, 'Vivek Varma', 'Wheel', 'symbol/a5.png', 'Chairman', 0),
(25, 'Kamalesh Pawar', 'Tree', 'symbol/tree.jfif', 'Secretary', 0),
(26, 'Ajinkya Patil', 'Computer', 'symbol/cmptr.jfif', 'Chairman', 0),
(27, 'Vaibhav Sonar', 'Helicopter', 'symbol/helicptr.jfif', 'Secretary', 0);

DROP TABLE IF EXISTS phno_change;
CREATE TABLE phno_change (
  id int(255) NOT NULL AUTO_INCREMENT,
  vname varchar(50) NOT NULL,
  idname varchar(20) NOT NULL,
  idcard varchar(300) NOT NULL,
  dob varchar(50) NOT NULL,
  old_phno varchar(15) NOT NULL,
  new_phno varchar(15) NOT NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DROP TABLE IF EXISTS register;
CREATE TABLE register (
  id int(255) NOT NULL AUTO_INCREMENT,
  fname varchar(50) NOT NULL DEFAULT '',
  lname varchar(50) NOT NULL DEFAULT '',
  idname varchar(50) NOT NULL DEFAULT '',
  idnum varchar(50) NOT NULL DEFAULT '',
  idcard varchar(300) NOT NULL DEFAULT '',
  inst_id varchar(20) NOT NULL DEFAULT '',
  dob date DEFAULT NULL,
  gender varchar(10) NOT NULL DEFAULT '',
  phone varchar(15) NOT NULL,
  address varchar(100) NOT NULL DEFAULT '',
  verify varchar(10) NOT NULL DEFAULT 'no',
  status varchar(11) NOT NULL DEFAULT 'not voted',
  email varchar(100) NOT NULL DEFAULT '',
  usn varchar(20) NOT NULL DEFAULT '',
  password varchar(255) NOT NULL DEFAULT '',
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Demo voter. Phone 9000000001, already verified, has not voted yet.
-- The password column is not checked anywhere in the login flow (login is phone + OTP),
-- it is here so the register form's insert has somewhere to land.
INSERT INTO register
  (id, fname, lname, idname, idnum, idcard, inst_id, dob, gender, phone, address,
   verify, status, email, usn, password)
VALUES
  (1, 'Demo', 'Voter', 'Other ID Card', 'DEMO0001', 'res/user3.jpg', 'DEMO01',
   '2003-01-01', 'other', '9000000001', 'Demo address',
   'yes', 'not voted', 'demo.22cs001@sode-edu.in', '1SM22CS001',
   '$2b$12$h9KQTXBADnu9rUbwHR//nuheS25TUZhDcmPHImRSl5Xoh9N7nKlNC');

DROP TABLE IF EXISTS voting;
CREATE TABLE voting (
  id int(50) NOT NULL AUTO_INCREMENT,
  voting_title varchar(50) NOT NULL,
  vot_start_date datetime NOT NULL,
  vot_end_date datetime NOT NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO voting (id, voting_title, vot_start_date, vot_end_date) VALUES
(1, 'Student Council Election 2026', '2026-01-01 00:00:00', '2030-12-31 23:59:59');

SET FOREIGN_KEY_CHECKS = 1;
