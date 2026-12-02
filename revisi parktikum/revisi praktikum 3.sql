use yummers;


-- no 1

select s.student_id, s.student_name, sp.program_name, s.gpa
    from student as s
join study_program as sp on s.program_id = sp.program_id
where gpa >= 3.5 and program_name = 'Informatics Engineering';


 -- no 2
select c.competition_id, c.competition_name, c.team_quota, c.start_date
    from competition as c
where c.category = 'Software' and c.competition_status = 'Open';


-- no 3

select t.team_name, c.competition_name, p.presentation_time, p.location
    from presentation_schedule as p
join team as t on p.team_id = t.team_id
join competition as c on t.competition_id = c.competition_id
where p.presentation_time >= '2026-11-1' and p.presentation_time < '2026-12-01';

-- no 4
select r.registration_id, t.team_name, c.competition_name, r.registration_time
    from registration as r
join team as t on r.team_id = t.team_id
join competition as c on t.competition_id = c.competition_id
where registration_status = 'Accepted' and registration_time >= '2026-11-01' and registration_time < '2026-11-08'
order by registration_time asc ;

-- no 5
select c.competition_name, c.team_quota, count(distinct r.registration_id) as accepted_team_count
    from competition as c
left join team as t on c.competition_id = t.competition_id
left join registration as r on t.team_id = r.team_id and registration_status = 'Accepted'
group by c.competition_name, c.team_quota
order by count( r.registration_id) desc, c.competition_name asc ;

-- no 6
select s.sponsor_name, count(distinct f.competition_id) as funded_competition_count, sum(f.amount) as total_funding
    from funding as f
join sponsor as s on f.sponsor_id = s.sponsor_id
group by f.sponsor_id, s.sponsor_name having sum(f.amount) > 2000000
order by sum(f.amount) desc ;

-- no 7
select s.student_id, s.student_name, st.program_name, s.gpa
    from student as s
join study_program as st on s.program_id = st.program_id
where s.gpa > (select avg(gpa) from student)
order by  s.gpa desc, s.student_name asc ;


-- no 8
select t.team_name, c.competition_name, r.registration_time
    from team as t
join competition as c on t.competition_id = c.competition_id
join registration as r on t.team_id = r.team_id
where registration_time < all (select r.registration_time
                               from registration as r
                               where r.team_id in (
                                   select t.team_id
                                       from team as t
                                       where t.competition_id in (
                                           select c.competition_id
                                               from competition as c
                                               where c.category = 'Hardware'
                                                 )
                                   )) and r.registration_status = 'Accepted'
order by r.registration_time asc;

-- no 9
select s.student_id, s.student_name
    from student as s
join study_program as st on s.program_id = st.program_id
where st.program_name = 'Informatics Engineering' and not s.student_id in (select t.student_id
                                                                  from team_member as t
                                                                  where t.team_id in (
                                                                      select t2.team_id
                                                                      from team as t2
                                                                      where t2.team_id in (
                                                                          select p.team_id
                                                                          from registration as p
                                                                          where registration_status = 'Accepted'
                                                                          )
                                                                      ))
order by s.student_id asc ;

-- no 10

select c.competition_name, c.category, f.total_funding
from competition as c
join (
    select competition_id, sum(amount) as total_funding
    from funding
    group by competition_id
) as f on c.competition_id = f.competition_id
where 2 <= (
    select count(*)
    from team as t
    where t.competition_id = c.competition_id
      and t.team_id in (
          select r.team_id
          from registration as r
          where r.registration_status = 'Accepted'
      )
)
and f.total_funding > (
    select avg(comp_total)
    from (
        select sum(amount) as comp_total
        from funding
        group by competition_id
    ) as sub
)
order by f.total_funding desc;
