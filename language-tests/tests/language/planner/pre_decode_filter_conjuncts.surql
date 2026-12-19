/**
[env]
namespace = true
database = true
auth = { level = "owner" }

[test]
reason = """
	A scan judges from a record's stored bytes the conjuncts of its filter that
	compare a stored field with a literal, even when other conjuncts cannot be
	judged there. `AND` stops at its first falsy operand, so no conjunct
	written after one that may raise is judged from the bytes: the cast still
	raises for the record a later conjunct refuses, over a table scan, over a
	key-range scan and in an UPDATE's WHERE. A conjunct that cannot raise,
	such as a comparison of two fields or of a record-id component, does not
	stop the shape. A path through a record link may raise too: the computed
	field of the linked record still raises for the record a later conjunct,
	or the right operand of a nested AND, refuses. A comparison with a range
	does not stop the shape.
"""

[[test.results]]
value = "NONE"

[[test.results]]
value = "[{ a: 1, id: pc:1, s: '1' }]"

[[test.results]]
value = "[{ a: 2, id: pc:2, s: 'x' }]"

[[test.results]]
value = '''
'ProjectValue [ctx: Db] [expr: id]
    TableScan [ctx: Db] [table: pc, direction: Forward, predicate: a = 1 AND <int> s = 1, pre_decode_filter: yes]
''''

[[test.results]]
value = "[pc:1]"

[[test.results]]
value = '''
'ProjectValue [ctx: Db] [expr: id]
    Filter [ctx: Db] [predicate: <int> s = 1 AND a = 1]
        TableScan [ctx: Db] [table: pc, direction: Forward]
''''

[[test.results]]
error = "Could not cast into `int` using input `'x'`"

[[test.results]]
value = '''
'ProjectValue [ctx: Db] [expr: id]
    TableScan [ctx: Db] [table: pc, direction: Forward, predicate: s != a AND a = 1 AND <int> s = 1, pre_decode_filter: yes]
''''

[[test.results]]
value = "[pc:1]"

[[test.results]]
value = "NONE"

[[test.results]]
value = "NONE"

[[test.results]]
value = "[{ a: 1, g: 'a', id: pk:['a', 1], n: 1, s: '1' }]"

[[test.results]]
value = "[{ a: 2, g: 'a', id: pk:['a', 2], n: 2, s: 'x' }]"

[[test.results]]
value = '''
"ProjectValue [ctx: Db] [expr: n]
    ProjectLayer [ctx: Db] [columns: n = id[1] : int @key]
        KeyRangeScan [ctx: Db] [table: pk, key: g = 'a', direction: Forward, residual: yes, predicate: g = 'a' AND a = 1 AND <int> s = 1, pre_decode_filter: yes]
"'''

[[test.results]]
value = "[1]"

[[test.results]]
value = '''
"ProjectValue [ctx: Db] [expr: n]
    ProjectLayer [ctx: Db] [columns: n = id[1] : int @key]
        Filter [ctx: Db] [predicate: g = 'a' AND <int> s = 1 AND a = 1]
            KeyRangeScan [ctx: Db] [table: pk, key: g = 'a', direction: Forward, residual: yes]
"'''

[[test.results]]
error = "Could not cast into `int` using input `'x'`"

[[test.results]]
value = '''
"WriteOperator [ctx: Db] [form: UPDATE]
    SelectProject [ctx: Db] [projections: *]
        KeyRangeScan [ctx: Db] [table: pk, key: g = 'a', direction: Forward, residual: yes]
"'''

[[test.results]]
value = "[1]"

[[test.results]]
value = '''
"WriteOperator [ctx: Db] [form: UPDATE]
    SelectProject [ctx: Db] [projections: *]
        KeyRangeScan [ctx: Db] [table: pk, key: g = 'a', direction: Forward, residual: yes]
"'''

[[test.results]]
error = "Could not cast into `int` using input `'x'`"

[[test.results]]
value = "NONE"

[[test.results]]
value = "[]"

[[test.results]]
value = "NONE"

[[test.results]]
value = "NONE"

[[test.results]]
value = "[]"

[[test.results]]
error = "Could not cast into `int` using input `'x'`"

[[test.results]]
error = "Could not cast into `int` using input `'x'`"

[[test.results]]
error = "Could not cast into `int` using input `'x'`"

[[test.results]]
value = '''
"ProjectValue [ctx: Db] [expr: id]
    TableScan [ctx: Db] [table: pl, direction: Forward, predicate: (a INSIDE 1..=1 OR s = 'z') AND s != 'x', pre_decode_filter: yes]
"'''
*/

DEFINE TABLE pc SCHEMALESS;
CREATE pc:1 SET a = 1, s = '1';
CREATE pc:2 SET a = 2, s = 'x';

EXPLAIN SELECT VALUE id FROM pc WHERE a = 1 AND <int>s = 1;
SELECT VALUE id FROM pc WHERE a = 1 AND <int>s = 1;
EXPLAIN SELECT VALUE id FROM pc WHERE <int>s = 1 AND a = 1;
SELECT VALUE id FROM pc WHERE <int>s = 1 AND a = 1;
EXPLAIN SELECT VALUE id FROM pc WHERE s != a AND a = 1 AND <int>s = 1;
SELECT VALUE id FROM pc WHERE s != a AND a = 1 AND <int>s = 1;

DEFINE TABLE pk SCHEMALESS;
DEFINE FIELD id ON pk TYPE [g: string, n: int];
CREATE pk SET g = 'a', n = 1, a = 1, s = '1';
CREATE pk SET g = 'a', n = 2, a = 2, s = 'x';

EXPLAIN SELECT VALUE n FROM pk WHERE g = 'a' AND a = 1 AND <int>s = 1;
SELECT VALUE n FROM pk WHERE g = 'a' AND a = 1 AND <int>s = 1;
EXPLAIN SELECT VALUE n FROM pk WHERE g = 'a' AND <int>s = 1 AND a = 1;
SELECT VALUE n FROM pk WHERE g = 'a' AND <int>s = 1 AND a = 1;
EXPLAIN UPDATE pk SET seen = true WHERE g = 'a' AND a = 1 AND <int>s = 1 RETURN VALUE n;
UPDATE pk SET seen = true WHERE g = 'a' AND a = 1 AND <int>s = 1 RETURN VALUE n;
EXPLAIN UPDATE pk SET seen = true WHERE g = 'a' AND <int>s = 1 AND a = 1 RETURN VALUE n;
UPDATE pk SET seen = true WHERE g = 'a' AND <int>s = 1 AND a = 1 RETURN VALUE n;

DEFINE TABLE pu SCHEMALESS;
CREATE pu:1 SET s = 'x' RETURN NONE;
DEFINE FIELD bad ON pu COMPUTED <int>s;
DEFINE TABLE pl SCHEMALESS;
CREATE pl:1 SET link = pu:1, a = 2, s = '1' RETURN NONE;

SELECT VALUE id FROM pl WHERE link.bad = 1 AND a = 1;
SELECT VALUE id FROM pl WHERE link.bad = 1 AND a = 1 AND <int>s = 1;
SELECT VALUE id FROM pl WHERE (link.bad = 1 AND a = 1) OR a = 3;
EXPLAIN SELECT VALUE id FROM pl WHERE (a IN 1..=1 OR s = 'z') AND s != 'x';
