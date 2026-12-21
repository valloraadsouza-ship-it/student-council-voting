with inserted_election as (
  insert into public.elections (title, description, opens_at, closes_at, is_active)
  values (
    'Student Council Election',
    'Vote for your Student Council representative. Each student may cast one vote for this election.',
    now(),
    now() + interval '7 days',
    true
  )
  returning id
)
insert into public.candidates (election_id, full_name, grade_or_class, manifesto)
select
  inserted_election.id,
  c.full_name,
  c.grade_or_class,
  c.manifesto
from inserted_election
cross join (
  values
    ('Maya Lin', 'Grade 11', 'More study spaces, longer library hours, and student-led club fairs.'),
    ('Jordan Patel', 'Grade 10', 'Better event transparency, intramural sports leagues, and peer tutoring.'),
    ('Samira Haddad', 'Grade 12', 'Eco-friendly campus initiatives, mental wellness check-ins, and town halls.')
) as c(full_name, grade_or_class, manifesto);
