-- 문제 1. 학과별 학생 수와 평균 키
-- student, department 테이블을 활용하세요.
-- 각 학과의 이름, 학생 수, 평균 키를 출력하세요.

-- 조건
-- 학생 수가 2명 이상인 학과만 출력하세요.
-- 평균 키는 소수점 첫째 자리까지 표시하세요.
-- 학생 수가 많은 학과부터 정렬하세요.

-- 출력 컬럼 : 학과명, 학생수, 평균키

select * from student;
select * from department;

select d.dname 학과명, count(*) 학생수, round(avg(s.height),1) 평균키
from student s, department d
where s.deptno1 = d.deptno
group by d.dname
having count(*) >= 2
order by count(*) desc;

━━━━━━━━━━━━━━━━━━━━
-- 문제 2. 학과 평균보다 몸무게가 적은 학생
-- student, department 테이블을 활용하세요.
-- 자신이 속한 1전공 학과의 평균 몸무게보다 몸무게가 적은 학생들을 조회하세요.

-- 조건
-- 해당 학과의 평균 몸무게를 함께 출력하세요.
-- 평균 몸무게는 소수점 첫째 자리까지 표시하세요.
-- 몸무게가 적은 순서대로 정렬하세요.

-- 출력 컬럼 : 학생명, 학과명, 몸무게, 학과평균몸무게

select * from student;
select * from department;

select s.name 학생명, d.dname 학과명, s.weight 몸무게,
	round((select avg(s2.weight)
		   from student s2
		   where s2.deptno1 = s.deptno1),1) as "학과평균몸무게"
from student s, department d
where s.deptno1 = d.deptno
and s.weight < (select avg(s2.weight)
				from student s2
				where s2.deptno1 = s.deptno1)
order by s.weight asc;

━━━━━━━━━━━━━━━━━━━━
-- 문제 3. 전체 평균보다 연봉이 높은 부서
-- emp2, dept2 테이블을 활용하세요.
-- 전체 직원의 평균 연봉보다 부서 평균 연봉이 높은 부서들을 조회하세요.

-- 조건
-- 부서별 소속 직원 수를 함께 출력하세요.
-- 평균 연봉은 소수점 이하를 절삭하세요.
-- 평균 연봉이 높은 순서대로 정렬하세요.

-- 출력 컬럼 : 부서명, 직원수, 평균연봉

select * from emp2;
select * from dept2;

select d.dname 부서명, count(*) 직원수, to_char(trunc(avg(e.pay)), 'fm999,999,999') as "평균연봉"
from emp2 e, dept2 d
where e.deptno = d.dcode
group by d.dcode, d.dname
having avg(e.pay) > (select avg(pay)
						from emp2)
order by avg(e.pay) desc;

━━━━━━━━━━━━━━━━━━━━
-- 문제 4. 직급별 두 번째로 높은 연봉
-- emp2 테이블을 활용하세요.
-- 각 직급에서 두 번째로 높은 연봉을 받는 직원의 정보를 조회하세요.

-- 조건
-- 직급이 NULL인 직원은 제외하세요.
-- 동일한 연봉은 동일 순위로 처리하세요.
-- 두 번째로 높은 서로 다른 연봉을 받는 직원을 모두 출력하세요.
-- 해당 순위의 직원이 없는 직급은 제외하세요.
-- 연봉이 높은 순서대로 정렬하세요.

-- 출력 컬럼 : 직원명, 직급, 연봉

select * from emp2;

select name 직원명, position 직급, to_char(pay, 'fm999,999,999') 연봉
from(select name, position, pay,
		dense_rank() over (partition by position order by pay desc) as 순위
	 from emp2
	 where position is not null
) as result
where 순위 = 2
order by pay desc;

━━━━━━━━━━━━━━━━━━━━
-- 문제 5. 지도 학생이 많은 교수 찾기
-- professor, student, department 테이블을 활용하세요.
-- 자신이 속한 학과의 교수 1인당 평균 지도 학생 수보다 더 많은 학생을 지도하는 교수를 조회하세요.

-- 조건
-- 학생의 profno를 기준으로 지도교수를 판단하세요.
-- 지도 학생이 없는 교수도 평균 계산에 포함하세요.
-- 같은 학과 교수들의 평균 지도 학생 수도 함께 출력하세요.
-- 평균 지도 학생 수는 소수점 첫째 자리까지 표시하세요.
-- 지도 학생 수가 많은 순서대로 정렬하세요.

-- 출력 컬럼 : 교수명, 학과명, 지도학생수, 학과평균지도학생수

select * from professor;
select * from student;
select * from department;

select result.name 교수명,
	   result.dname 학과명,
	   result.학생수 지도학생수,
	   round (result.평균, 1) 학과평균지도학생수
from (select p.name, d.dname, p.deptno,
			count(s.profno) as 학생수,
			avg(count(s.profno)) over (partition by p.deptno) as 평균
	 from professor p
	 left join student s on p.profno = s.profno,
	 	  department d
	 where p.deptno = d.deptno
	 group by p.profno, p.name, p.deptno, d.dname
) as result
where result.학생수 > result.평균
order by result.학생수 desc;

━━━━━━━━━━━━━━━━━━━━
-- 문제 6. 학과 평균 이상의 성적을 받은 학생
-- student, score, department 테이블을 활용하세요.
-- 자신이 속한 1전공 학과의 평균 총점 이상을 받은 학생들을 조회하세요.

-- 조건
-- score.total을 성적 기준으로 사용하세요.
-- 학과별 평균 총점을 함께 출력하세요.
-- 평균 총점은 소수점 첫째 자리까지 표시하세요.
-- 총점이 높은 순서대로 정렬하세요.

-- 출력 컬럼 : 학생명, 학과명, 총점, 학과평균총점

select * from student;
select * from score;
select * from department;

select result.name 학생명,
	   result.dname 학과명,
	   result.total 총점,
	   round(result.평균, 1) 학과평균총점
from(select s.name, d.dname, s.deptno1, sc.total,
			avg(sc.total) over (partition by s.deptno1) as 평균
	from student s, score sc, department d
	where s.studno = sc.studno
	and s.deptno1 = d.deptno
) as result
where result.total >= result.평균
order by result.total desc;

━━━━━━━━━━━━━━━━━━━━
-- 문제 7. 특정 직원을 기준으로 연봉 비교
-- emp2, dept2 테이블을 활용하세요.
-- 'AL Pacino'와 같은 근무지역에 속하면서, 'AL Pacino'보다 연봉을 많이 받는 직원들을 조회하세요.

-- 조건
-- 근무지역은 dept2.area를 기준으로 판단하세요.
-- 같은 부서가 아니더라도 근무지역이 같으면 포함하세요.
-- 연봉이 높은 순서대로 정렬하세요.

-- 출력 컬럼 : 직원명, 부서명, 근무지역, 연봉

select * from emp2;
select * from dept2;

select e.name 직원명, d.dname 부서명, d.area 근무지역, e.pay 연봉
from emp2 e, dept2 d
where e.deptno = d.dcode
and d.area = (select d2.area
			  from emp2 e2, dept2 d2
			  where e2.deptno = d2.dcode
			  and e2.name = 'AL Pacino')
and e.pay > (select pay 
			 from emp2
			 where name = 'AL Pacino')
order by e.pay desc;
-- 현재 2가지 조건이 맞지 않아 결과값이 나오지 않음
-- 조건1_'AL Pacino'와 근무지역이 같아야함
-- 조건2_'AL Pacino'보다 연봉이 높아야 함

━━━━━━━━━━━━━━━━━━━━
-- 문제 8. 학과별 최고 성적과 최저 성적의 차이
-- student, score, department 테이블을 활용하세요.
-- 각 학과의 최고 성적과 최저 성적의 차이를 구하고, 그 차이가 전체 학생의 최고 성적과 최저 성적 차이의 절반보다 큰 학과를 조회하세요.

-- 조건
-- score.total을 성적 기준으로 사용하세요.
-- 학생의 1전공을 기준으로 학과를 구분하세요.
-- 학과별 최고점과 최저점, 점수 차이를 출력하세요.
-- 점수 차이가 큰 순서대로 정렬하세요.

-- 출력 컬럼 : 학과명, 최고점, 최저점, 점수차이

select * from student;
select * from score;
select * from department;

select d.dname 학과명, max(sc.total) 최고점, min(sc.total) 최저점, max(sc.total) - min(sc.total) 점수차이
from student s, score sc, department d
where s.studno = sc.studno
and s.deptno1 = d.deptno
group by d.deptno, d.dname
having max(sc.total) - min(sc.total) > ( select (max(total) - min(total)) / 2.0 from score )
order by max(sc.total) - min(sc.total) desc;

━━━━━━━━━━━━━━━━━━━━
-- 문제 9. 직급별 평균 연봉 초과 직원 비율
-- emp2 테이블을 활용하세요.
-- 각 직급에서 해당 직급의 평균 연봉보다 많은 연봉을 받는 직원의 비율을 계산하세요.

-- 조건
-- 직급이 NULL인 직원은 제외하세요.
-- 직급별 전체 직원 수를 구하세요.
-- 직급별 평균 연봉보다 많이 받는 직원 수를 구하세요.
-- 전체 직원 수 대비 평균 연봉 초과 직원의 비율을 백분율로 출력하세요.
-- 비율은 소수점 첫째 자리까지 표시하세요.
-- 비율이 높은 직급부터 정렬하세요.

-- 출력 컬럼 : 직급, 전체직원수, 평균초과직원수, 비율(%)

select * from emp2; --position 하나를 기준으로 여러 직급의 결과 출력

select result.position 직급, 
	   count(*) 전체직원수, 
	   count(case when result.pay > result.평균연봉 then 1 end) 평균초과직원수, 
	   round(count(case when result.pay > result.평균연봉 then 1 end) * 100.0 / count(*), 1) as "비율(%)" 
from(select position, pay,
			avg(pay) over (partition by position) as 평균연봉
			from emp2
			where position is not null --직급이 NULL인 직원은 제외
)as result
group by result.position
order by "비율(%)" desc; --"비율(%)"표기 대신 SELECT문에 작성한 출력 칼럼의 네 번째 순서인 '4'로도 표기 가능

━━━━━━━━━━━━━━━━━━━━
-- 문제 10. 학과별 학생 키 순위
-- student, department 테이블을 활용하세요.
-- 각 학과에서 키가 큰 순서대로 순위를 부여한 후, 상위 2위까지의 학생들을 조회하세요.

-- 조건
-- 학생의 1전공을 기준으로 학과를 구분하세요.
-- 학과별로 독립적으로 순위를 계산하세요.
-- 키가 같으면 동일한 순위로 처리하고, 다음 순위는 동점자 수만큼 건너뛰세요.
-- 같은 순위의 학생은 모두 출력하세요.
-- 학과번호 오름차순, 순위 오름차순으로 정렬하세요.

-- 출력 컬럼 : 학과명, 학생명, 키, 학과내순위

select * from student;
select * from department;

select result.dname 학과명,
	   result.name 학생명,
	   result.height 키,
	   result.순위 학과내순위
from(select d.dname, s.name, s.height, s.deptno1,
			rank() over (partition by s.deptno1 order by s.height desc) as 순위
	 from student s, department d
	 where s.deptno1 = d.deptno
) as result
where result.순위 <= 2 --상위 2위까지
order by result.deptno1 asc, result.순위 asc;