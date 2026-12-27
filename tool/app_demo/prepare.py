"""Finish the synthetic fixture. Inputs are limited to the two packaged catalogs and the fresh Drift file."""
import gzip
import random
import sqlite3
from pathlib import Path
from datetime import datetime, timezone

root = Path('build/app_demo')
rng = random.Random(168)
today = int(datetime(2026, 6, 1, tzinfo=timezone.utc).timestamp())
first = today - 29 * 86400
db = sqlite3.connect(root / 'seed.sqlite')
db.execute("PRAGMA foreign_keys=ON")
db.execute("ATTACH DATABASE 'assets/db/train_libre_base_foods.db' AS foods")
with db:
    run = db.execute
    run("INSERT INTO profiles(id,username,gender,height,birthday) VALUES('demo','Demo','male',184,820454400)")
    run("INSERT INTO app_settings(id,user_id,target_calories,target_protein,target_carbs,target_fat,target_steps) VALUES('settings','demo',2450,185,240,75,10000)")
    for table, field in [('measurements','date'),('set_logs','created_at'),('workout_logs','start_time')]:
        run(f'DELETE FROM {table} WHERE {field} < ?', (first,))
    run('UPDATE daily_goals_history SET created_at=?,updated_at=? WHERE created_at<?', (first,first,first))
    run('''INSERT INTO user_goals(id,preset,title,start_date,baseline_measurement_id,baseline_value_kg,baseline_date,desired_weekly_rate_kg,is_nutrition_driver,created_at,updated_at)
        SELECT 'demo-goal','loseWeight','−0.3 kg / 7 d',date,id,value,date,-0.3,1,date,date FROM measurements WHERE type='weight' ORDER BY date LIMIT 1''')
    run('DELETE FROM macro_entries')
    run("""INSERT INTO products(id,barcode,name,name_de,name_en,name_fr,name_it,name_ja,calories,protein,carbs,fat,sugar,fiber,salt,source,category,is_fluid,is_liquid)
        SELECT trim(barcode, ''''),trim(barcode, ''''),name,name_de,name_en,name_fr,name_it,name_ja,coalesce(calories,0),coalesce(protein,0),coalesce(carbs,0),coalesce(fat,0),sugar,fiber,salt,'base',category,coalesce(is_fluid,0),coalesce(is_fluid,0) FROM foods.products""")
    run("INSERT INTO supplements(id,name,dose,unit,daily_goal) VALUES('creatine','Creatine',5,'g',5)")
    for day in range(30):
        start = first + day * 86400
        if day % 8 != 2:
            run("INSERT INTO supplement_logs(id,supplement_id,taken_at,amount,unit) VALUES(?,'creatine',?,5,'g')",(f'log{day}',start+9*3600))
        meals = [
            ('breakfast',8, [('rolled_oats',85),('skyr_natural',250),('banana',120)]),
            ('lunch',13,[('rice_white_cooked' if day%2 else 'rice_brown_cooked',260),('chicken_breast_cooked',185),('broccoli',160),('olive_oil',12)]),
            ('snack',16,[('almond',30),('apple',165),('low_fat_quark',180)]),
            ('dinner',19,[('salmon_raw' if day%3 else 'chicken_breast_cooked',185),('rice_brown_cooked',220),('broccoli',130)])]
        for kind,hour,items in meals:
            if day in (4,13,22,29) and kind=='snack': continue
            if day in (8,18) and kind=='dinner': continue
            for key,amount in items:
                stamp=start+hour*3600+900
                run('''INSERT INTO nutrition_logs(id,product_id,legacy_barcode,consumed_at,created_at,updated_at,amount,meal_type)
                    VALUES(?,?,?,?,?,?,?,?)''',(f'{kind}-{day}-{key}','base_food_'+key,'base_food_'+key,stamp,stamp,stamp,round(amount*rng.uniform(.85,1.14)),kind))
    run("UPDATE products SET usage_count=(SELECT count(*) FROM nutrition_logs n WHERE n.product_id=products.id)")
    # Link the illustrative set names to exact catalog movements, then derive runnable templates.
    for name,eid in [('Lateral Raise','348'),('Seated Row','1698'),('Squats','371'),('Standing Calf Raises','622')]:
        run("UPDATE set_logs SET exercise_id=? WHERE exercise_name_snapshot=?",(eid,name))
    run("UPDATE set_logs SET exercise_name_snapshot=(SELECT name FROM exercise_translations e WHERE e.exercise_id=set_logs.exercise_id AND e.language_code='en')")
    for pos,name in enumerate(['Pull','Legs','Push']):
        run('INSERT INTO routines(id,name,sort_order) VALUES(?,?,?)',(name,name,pos))
        run("UPDATE workout_logs SET routine_id=? WHERE routine_name_snapshot LIKE ?",(name,name+'%'))
        last=run('SELECT id FROM workout_logs WHERE routine_id=? ORDER BY start_time DESC LIMIT 1',(name,)).fetchone()[0]
        for block,eid,kg,reps in run("SELECT exercise_block,exercise_id,weight,reps FROM set_logs WHERE workout_log_id=? GROUP BY exercise_block ORDER BY exercise_block",(last,)).fetchall():
            key=f'{name}{block}'
            run('INSERT INTO routine_exercises(id,routine_id,exercise_id,order_index,pause_seconds) VALUES(?,?,?,?,90)',(key,name,eid,block))
            for i in range(3):
                run('INSERT INTO routine_set_templates(id,routine_exercise_id,target_weight,target_reps,target_rpe) VALUES(?,?,?,?,8)',(f'{key}-{i}',key,kg,str(reps)))
    run('CREATE TABLE demo_pulse(sampled_at INTEGER PRIMARY KEY, bpm REAL, resting INTEGER)')
    for stamp,mean in run('SELECT bucket_start_ms,sum_bpm/sample_count FROM pulse_hourly_aggregates').fetchall():
        for i in range(6):
            ts = stamp + (i*10+1)*60000
            if ts <= (today+20*3600+900)*1000:
                run('INSERT INTO demo_pulse VALUES(?,?,0)',(ts,mean+rng.randint(-6,6)))
        if stamp//3600000%24==6:
            run('INSERT INTO demo_pulse VALUES(?,?,1)',(stamp,mean-2+rng.randint(-3,3)))
    for table in ['profiles','app_settings','routines','routine_exercises','routine_set_templates','supplements','supplement_logs','products']:
        run(f'UPDATE {table} SET created_at=?,updated_at=?',(first,first))
    assert not run('PRAGMA foreign_key_check').fetchall()
    for table,field in [('sleep_nightly_analyses','night_date'),('sleep_canonical_heart_rate_samples','session_id'),('demo_pulse','sampled_at/86400000'),('pulse_hrv_samples','start_ms/86400000'),('nutrition_logs','consumed_at/86400'),('health_step_segments','start_at/86400')]:
        assert run(f'SELECT count(DISTINCT {field}) FROM {table}').fetchone()[0]==30, table
    assert run("SELECT count(*) FROM profiles WHERE username='Demo'").fetchone()[0]==1
    assert run("SELECT count(*) FROM products WHERE barcode='2980922012010'").fetchone()[0]==1
db.execute('VACUUM')
db.close()
(root/'demo.sqlite.gzbin').write_bytes(gzip.compress((root/'seed.sqlite').read_bytes(),mtime=0))
