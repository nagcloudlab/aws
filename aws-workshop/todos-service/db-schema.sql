


create database todos;
use todos;

create table todos (
    id varchar(12) primary key,
    title varchar(255) not null,
    completed boolean default false
);

insert into todos (id, title, completed) values ('1', 'Learn SQL', true);
insert into todos (id, title, completed) values ('2', 'Build a REST API', false);
insert into todos (id, title, completed) values ('3', 'Write Documentation', false);