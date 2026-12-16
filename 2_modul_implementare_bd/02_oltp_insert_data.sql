INSERT INTO treasure_oltp.countries (country_name, iso_code) VALUES ('Romania', 'RO');
INSERT INTO treasure_oltp.countries (country_name, iso_code) VALUES ('Hungary', 'HU');
INSERT INTO treasure_oltp.countries (country_name, iso_code) VALUES ('Bulgaria', 'BG');
INSERT INTO treasure_oltp.countries (country_name, iso_code) VALUES ('Austria', 'AT');

INSERT INTO treasure_oltp.cities (country_id, city_name) VALUES (1, 'Bucharest');
INSERT INTO treasure_oltp.cities (country_id, city_name) VALUES (1, 'Cluj-Napoca');
INSERT INTO treasure_oltp.cities (country_id, city_name) VALUES (2, 'Budapest');
INSERT INTO treasure_oltp.cities (country_id, city_name) VALUES (3, 'Sofia');
INSERT INTO treasure_oltp.cities (country_id, city_name) VALUES (4, 'Vienna');

INSERT INTO treasure_oltp.locations (city_id, location_name, address, latitude, longitude)
VALUES (1, 'Location 1', 'Address 1', 44.435500, 26.102500);
INSERT INTO treasure_oltp.locations (city_id, location_name, address, latitude, longitude)
VALUES (1, 'Location 2', 'Address 2', 44.441300, 26.097300);
INSERT INTO treasure_oltp.locations (city_id, location_name, address, latitude, longitude)
VALUES (2, 'Location 3', 'Address 3', 46.769400, 23.589900);
INSERT INTO treasure_oltp.locations (city_id, location_name, address, latitude, longitude)
VALUES (3, 'Location 4', 'Address 4', 47.507100, 19.045600);
INSERT INTO treasure_oltp.locations (city_id, location_name, address, latitude, longitude)
VALUES (3, 'Location 5', 'Address 5', 47.502200, 19.034700);
INSERT INTO treasure_oltp.locations (city_id, location_name, address, latitude, longitude)
VALUES (4, 'Location 6', 'Address 6', 42.695900, 23.332800);
INSERT INTO treasure_oltp.locations (city_id, location_name, address, latitude, longitude)
VALUES (5, 'Location 7', 'Address 7', 48.208500, 16.373100);
INSERT INTO treasure_oltp.locations (city_id, location_name, address, latitude, longitude)
VALUES (5, 'Location 8', 'Address 8', 48.184500, 16.312200);

INSERT INTO treasure_oltp.roles (role_name) VALUES ('Administrator');
INSERT INTO treasure_oltp.roles (role_name) VALUES ('Participant');
INSERT INTO treasure_oltp.roles (role_name) VALUES ('Moderator');
INSERT INTO treasure_oltp.roles (role_name) VALUES ('Organizer');
INSERT INTO treasure_oltp.roles (role_name) VALUES ('Analyst');

INSERT INTO treasure_oltp.categories (category_name) VALUES ('Category 1');
INSERT INTO treasure_oltp.categories (category_name) VALUES ('Category 2');
INSERT INTO treasure_oltp.categories (category_name) VALUES ('Category 3');
INSERT INTO treasure_oltp.categories (category_name) VALUES ('Category 4');
INSERT INTO treasure_oltp.categories (category_name) VALUES ('Category 5');

INSERT INTO treasure_oltp.difficulty_levels (level_name, base_points) VALUES ('Beginner', 10);
INSERT INTO treasure_oltp.difficulty_levels (level_name, base_points) VALUES ('Intermediate', 25);
INSERT INTO treasure_oltp.difficulty_levels (level_name, base_points) VALUES ('Advanced', 50);
INSERT INTO treasure_oltp.difficulty_levels (level_name, base_points) VALUES ('Expert', 100);
INSERT INTO treasure_oltp.difficulty_levels (level_name, base_points) VALUES ('Legend', 250);

INSERT INTO treasure_oltp.teams (team_name, created_at) VALUES ('Team 1', TIMESTAMP '2023-09-12 18:00:00');
INSERT INTO treasure_oltp.teams (team_name, created_at) VALUES ('Team 2', TIMESTAMP '2023-10-02 12:00:00');
INSERT INTO treasure_oltp.teams (team_name, created_at) VALUES ('Team 3', TIMESTAMP '2023-11-20 09:00:00');
INSERT INTO treasure_oltp.teams (team_name, created_at) VALUES ('Team 4', TIMESTAMP '2024-02-14 20:00:00');
INSERT INTO treasure_oltp.teams (team_name, created_at) VALUES ('Team 5', TIMESTAMP '2024-05-05 16:00:00');

INSERT INTO treasure_oltp.users (role_id, team_id, username, email, password_hash, registered_at, team_joined_at)
VALUES (2, 1, 'user1', 'user1@test.com', 'hash1', TIMESTAMP '2023-09-10 10:00:00', TIMESTAMP '2023-09-12 18:00:00');
INSERT INTO treasure_oltp.users (role_id, team_id, username, email, password_hash, registered_at, team_joined_at)
VALUES (2, 2, 'user2', 'user2@test.com', 'hash2', TIMESTAMP '2023-09-28 10:00:00', TIMESTAMP '2023-10-02 12:00:00');
INSERT INTO treasure_oltp.users (role_id, team_id, username, email, password_hash, registered_at, team_joined_at)
VALUES (2, 2, 'user3', 'user3@test.com', 'hash3', TIMESTAMP '2023-09-30 10:00:00', TIMESTAMP '2023-10-03 12:00:00');
INSERT INTO treasure_oltp.users (role_id, team_id, username, email, password_hash, registered_at, team_joined_at)
VALUES (2, 3, 'user4', 'user4@test.com', 'hash4', TIMESTAMP '2023-11-15 10:00:00', TIMESTAMP '2023-11-20 09:00:00');
INSERT INTO treasure_oltp.users (role_id, team_id, username, email, password_hash, registered_at, team_joined_at)
VALUES (2, 3, 'user5', 'user5@test.com', 'hash5', TIMESTAMP '2023-11-16 10:00:00', TIMESTAMP '2023-11-21 09:00:00');
INSERT INTO treasure_oltp.users (role_id, team_id, username, email, password_hash, registered_at, team_joined_at)
VALUES (2, 3, 'user6', 'user6@test.com', 'hash6', TIMESTAMP '2023-11-17 10:00:00', TIMESTAMP '2023-11-22 09:00:00');
INSERT INTO treasure_oltp.users (role_id, team_id, username, email, password_hash, registered_at, team_joined_at)
VALUES (2, 4, 'user7', 'user7@test.com', 'hash7', TIMESTAMP '2024-02-10 10:00:00', TIMESTAMP '2024-02-14 20:00:00');
INSERT INTO treasure_oltp.users (role_id, team_id, username, email, password_hash, registered_at, team_joined_at)
VALUES (2, 4, 'user8', 'user8@test.com', 'hash8', TIMESTAMP '2024-02-11 10:00:00', TIMESTAMP '2024-02-15 20:00:00');
INSERT INTO treasure_oltp.users (role_id, team_id, username, email, password_hash, registered_at, team_joined_at)
VALUES (2, 4, 'user9', 'user9@test.com', 'hash9', TIMESTAMP '2024-02-12 10:00:00', TIMESTAMP '2024-02-16 20:00:00');
INSERT INTO treasure_oltp.users (role_id, team_id, username, email, password_hash, registered_at, team_joined_at)
VALUES (2, 4, 'user10', 'user10@test.com', 'hash10', TIMESTAMP '2024-02-13 10:00:00', TIMESTAMP '2024-02-17 20:00:00');
INSERT INTO treasure_oltp.users (role_id, team_id, username, email, password_hash, registered_at, team_joined_at)
VALUES (2, 5, 'user11', 'user11@test.com', 'hash11', TIMESTAMP '2024-05-01 10:00:00', TIMESTAMP '2024-05-05 16:00:00');
INSERT INTO treasure_oltp.users (role_id, username, email, password_hash, registered_at)
VALUES (4, 'user12', 'user12@test.com', 'hash12', TIMESTAMP '2023-08-01 09:00:00');
INSERT INTO treasure_oltp.users (role_id, username, email, password_hash, registered_at)
VALUES (5, 'user13', 'user13@test.com', 'hash13', TIMESTAMP '2023-08-01 09:30:00');

INSERT INTO treasure_oltp.events (event_name, description, start_time, end_time)
VALUES ('Event 1', 'Description 1', TIMESTAMP '2024-03-16 10:00:00', TIMESTAMP '2024-03-16 16:00:00');
INSERT INTO treasure_oltp.events (event_name, description, start_time, end_time)
VALUES ('Event 2', 'Description 2', TIMESTAMP '2024-07-20 20:00:00', TIMESTAMP '2024-07-21 02:00:00');
INSERT INTO treasure_oltp.events (event_name, description, start_time, end_time)
VALUES ('Event 3', 'Description 3', TIMESTAMP '2025-04-12 09:00:00', TIMESTAMP '2025-04-12 15:00:00');
INSERT INTO treasure_oltp.events (event_name, description, start_time, end_time)
VALUES ('Event 4', 'Description 4', TIMESTAMP '2025-10-16 11:00:00', TIMESTAMP '2025-10-16 17:00:00');
INSERT INTO treasure_oltp.events (event_name, description, start_time, end_time)
VALUES ('Event 5', 'Description 5', TIMESTAMP '2026-05-09 10:00:00', TIMESTAMP '2026-05-09 17:00:00');
INSERT INTO treasure_oltp.events (event_name, description, start_time, end_time)
VALUES ('Event 6', 'Description 6', TIMESTAMP '2026-09-19 10:00:00', TIMESTAMP '2026-09-19 16:00:00');

INSERT INTO treasure_oltp.questions (event_id, location_id, difficulty_id, category_id, question_text, correct_answer)
VALUES (1, 1, 1, 1, 'Question 1', 'Answer 1');
INSERT INTO treasure_oltp.questions (event_id, location_id, difficulty_id, category_id, question_text, correct_answer)
VALUES (1, 2, 2, 2, 'Question 2', 'Answer 2');
INSERT INTO treasure_oltp.questions (event_id, location_id, difficulty_id, category_id, question_text, correct_answer)
VALUES (2, 4, 3, 3, 'Question 3', 'Answer 3');
INSERT INTO treasure_oltp.questions (event_id, location_id, difficulty_id, category_id, question_text, correct_answer)
VALUES (2, 5, 5, 4, 'Question 4', 'Answer 4');
INSERT INTO treasure_oltp.questions (event_id, location_id, difficulty_id, category_id, question_text, correct_answer)
VALUES (3, 3, 2, 5, 'Question 5', 'Answer 5');
INSERT INTO treasure_oltp.questions (event_id, location_id, difficulty_id, category_id, question_text, correct_answer)
VALUES (3, 3, 4, 1, 'Question 6', 'Answer 6');
INSERT INTO treasure_oltp.questions (event_id, location_id, difficulty_id, category_id, question_text, correct_answer)
VALUES (4, 6, 1, 2, 'Question 7', 'Answer 7');
INSERT INTO treasure_oltp.questions (event_id, location_id, difficulty_id, category_id, question_text, correct_answer)
VALUES (4, 6, 5, 3, 'Question 8', 'Answer 8');
INSERT INTO treasure_oltp.questions (event_id, location_id, difficulty_id, category_id, question_text, correct_answer)
VALUES (5, 7, 3, 4, 'Question 9', 'Answer 9');
INSERT INTO treasure_oltp.questions (event_id, location_id, difficulty_id, category_id, question_text, correct_answer)
VALUES (5, 8, 4, 5, 'Question 10', 'Answer 10');
INSERT INTO treasure_oltp.questions (event_id, location_id, difficulty_id, category_id, question_text, correct_answer)
VALUES (6, 1, 2, 1, 'Question 11', 'Answer 11');
INSERT INTO treasure_oltp.questions (event_id, location_id, difficulty_id, category_id, question_text, correct_answer)
VALUES (6, 2, 5, 2, 'Question 12', 'Answer 12');

INSERT INTO treasure_oltp.hints (question_id, hint_text, penalty_percent) VALUES (1, 'Hint 1', 10);
INSERT INTO treasure_oltp.hints (question_id, hint_text, penalty_percent) VALUES (2, 'Hint 2', 20);
INSERT INTO treasure_oltp.hints (question_id, hint_text, penalty_percent) VALUES (3, 'Hint 3', 10);
INSERT INTO treasure_oltp.hints (question_id, hint_text, penalty_percent) VALUES (4, 'Hint 4', 20);
INSERT INTO treasure_oltp.hints (question_id, hint_text, penalty_percent) VALUES (5, 'Hint 5', 10);
INSERT INTO treasure_oltp.hints (question_id, hint_text, penalty_percent) VALUES (6, 'Hint 6', 20);
INSERT INTO treasure_oltp.hints (question_id, hint_text, penalty_percent) VALUES (7, 'Hint 7', 10);
INSERT INTO treasure_oltp.hints (question_id, hint_text, penalty_percent) VALUES (8, 'Hint 8', 20);
INSERT INTO treasure_oltp.hints (question_id, hint_text, penalty_percent) VALUES (9, 'Hint 9', 10);
INSERT INTO treasure_oltp.hints (question_id, hint_text, penalty_percent) VALUES (10, 'Hint 10', 20);
INSERT INTO treasure_oltp.hints (question_id, hint_text, penalty_percent) VALUES (11, 'Hint 11', 10);
INSERT INTO treasure_oltp.hints (question_id, hint_text, penalty_percent) VALUES (12, 'Hint 12', 20);

INSERT INTO treasure_oltp.participations (team_id, event_id, registered_at) VALUES (1, 1, TIMESTAMP '2024-03-01 12:00:00');
INSERT INTO treasure_oltp.participations (team_id, event_id, registered_at) VALUES (2, 1, TIMESTAMP '2024-03-05 12:00:00');
INSERT INTO treasure_oltp.participations (team_id, event_id, registered_at) VALUES (4, 1, TIMESTAMP '2024-03-10 12:00:00');
INSERT INTO treasure_oltp.participations (team_id, event_id, registered_at) VALUES (3, 2, TIMESTAMP '2024-07-01 12:00:00');
INSERT INTO treasure_oltp.participations (team_id, event_id, registered_at) VALUES (4, 2, TIMESTAMP '2024-07-05 12:00:00');
INSERT INTO treasure_oltp.participations (team_id, event_id, registered_at) VALUES (5, 2, TIMESTAMP '2024-07-10 12:00:00');
INSERT INTO treasure_oltp.participations (team_id, event_id, registered_at) VALUES (1, 3, TIMESTAMP '2025-04-01 12:00:00');
INSERT INTO treasure_oltp.participations (team_id, event_id, registered_at) VALUES (3, 3, TIMESTAMP '2025-04-03 12:00:00');
INSERT INTO treasure_oltp.participations (team_id, event_id, registered_at) VALUES (5, 3, TIMESTAMP '2025-04-05 12:00:00');
INSERT INTO treasure_oltp.participations (team_id, event_id, registered_at) VALUES (2, 4, TIMESTAMP '2025-10-01 12:00:00');
INSERT INTO treasure_oltp.participations (team_id, event_id, registered_at) VALUES (4, 4, TIMESTAMP '2025-10-05 12:00:00');
INSERT INTO treasure_oltp.participations (team_id, event_id, registered_at) VALUES (5, 4, TIMESTAMP '2025-10-10 12:00:00');
INSERT INTO treasure_oltp.participations (team_id, event_id, registered_at) VALUES (1, 5, TIMESTAMP '2026-04-20 12:00:00');
INSERT INTO treasure_oltp.participations (team_id, event_id, registered_at) VALUES (2, 5, TIMESTAMP '2026-04-25 12:00:00');
INSERT INTO treasure_oltp.participations (team_id, event_id, registered_at) VALUES (3, 5, TIMESTAMP '2026-05-01 12:00:00');
INSERT INTO treasure_oltp.participations (team_id, event_id, registered_at) VALUES (3, 6, TIMESTAMP '2026-09-01 12:00:00');
INSERT INTO treasure_oltp.participations (team_id, event_id, registered_at) VALUES (4, 6, TIMESTAMP '2026-09-05 12:00:00');
INSERT INTO treasure_oltp.participations (team_id, event_id, registered_at) VALUES (5, 6, TIMESTAMP '2026-09-10 12:00:00');

INSERT INTO treasure_oltp.hint_usages (team_id, hint_id, used_at, points_deducted) VALUES (1, 2, TIMESTAMP '2024-03-16 11:05:00', 5);
INSERT INTO treasure_oltp.hint_usages (team_id, hint_id, used_at, points_deducted) VALUES (4, 1, TIMESTAMP '2024-03-16 10:15:00', 1);
INSERT INTO treasure_oltp.hint_usages (team_id, hint_id, used_at, points_deducted) VALUES (3, 4, TIMESTAMP '2024-07-20 23:20:00', 50);
INSERT INTO treasure_oltp.hint_usages (team_id, hint_id, used_at, points_deducted) VALUES (1, 6, TIMESTAMP '2025-04-12 10:50:00', 20);
INSERT INTO treasure_oltp.hint_usages (team_id, hint_id, used_at, points_deducted) VALUES (5, 5, TIMESTAMP '2025-04-12 09:45:00', 3);
INSERT INTO treasure_oltp.hint_usages (team_id, hint_id, used_at, points_deducted) VALUES (5, 6, TIMESTAMP '2025-04-12 13:00:00', 20);
INSERT INTO treasure_oltp.hint_usages (team_id, hint_id, used_at, points_deducted) VALUES (4, 8, TIMESTAMP '2025-10-16 15:10:00', 50);
INSERT INTO treasure_oltp.hint_usages (team_id, hint_id, used_at, points_deducted) VALUES (2, 9, TIMESTAMP '2026-05-09 10:50:00', 5);
INSERT INTO treasure_oltp.hint_usages (team_id, hint_id, used_at, points_deducted) VALUES (3, 10, TIMESTAMP '2026-05-09 13:55:00', 20);
INSERT INTO treasure_oltp.hint_usages (team_id, hint_id, used_at, points_deducted) VALUES (3, 12, TIMESTAMP '2026-09-19 12:50:00', 50);
INSERT INTO treasure_oltp.hint_usages (team_id, hint_id, used_at, points_deducted) VALUES (5, 12, TIMESTAMP '2026-09-19 15:00:00', 50);

INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (1, 1, 'Answer 1', 'Y', TIMESTAMP '2024-03-16 10:30:00', 10);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (1, 2, 'Answer 2', 'Y', TIMESTAMP '2024-03-16 11:15:00', 25);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (2, 1, 'Answer 1', 'Y', TIMESTAMP '2024-03-16 10:45:00', 10);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (2, 2, 'Wrong answer', 'N', TIMESTAMP '2024-03-16 12:00:00', 0);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (4, 1, 'Wrong answer', 'N', TIMESTAMP '2024-03-16 10:20:00', 0);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (4, 2, 'Answer 2', 'Y', TIMESTAMP '2024-03-16 11:40:00', 25);

INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (3, 3, 'Answer 3', 'Y', TIMESTAMP '2024-07-20 20:40:00', 50);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (3, 4, 'Wrong answer', 'N', TIMESTAMP '2024-07-20 23:30:00', 0);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (4, 3, 'Answer 3', 'Y', TIMESTAMP '2024-07-20 21:10:00', 50);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (4, 4, 'Answer 4', 'Y', TIMESTAMP '2024-07-21 00:45:00', 250);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (5, 3, 'Wrong answer', 'N', TIMESTAMP '2024-07-20 21:30:00', 0);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (5, 4, 'Wrong answer', 'N', TIMESTAMP '2024-07-21 01:15:00', 0);

INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (1, 5, 'Answer 5', 'Y', TIMESTAMP '2025-04-12 09:40:00', 25);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (1, 6, 'Wrong answer', 'N', TIMESTAMP '2025-04-12 11:00:00', 0);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (3, 5, 'Answer 5', 'Y', TIMESTAMP '2025-04-12 10:05:00', 25);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (3, 6, 'Answer 6', 'Y', TIMESTAMP '2025-04-12 12:30:00', 100);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (5, 5, 'Wrong answer', 'N', TIMESTAMP '2025-04-12 09:55:00', 0);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (5, 6, 'Answer 6', 'Y', TIMESTAMP '2025-04-12 13:10:00', 100);

INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (2, 7, 'Answer 7', 'Y', TIMESTAMP '2025-10-16 11:30:00', 10);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (2, 8, 'Wrong answer', 'N', TIMESTAMP '2025-10-16 14:00:00', 0);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (4, 7, 'Answer 7', 'Y', TIMESTAMP '2025-10-16 11:50:00', 10);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (4, 8, 'Answer 8', 'Y', TIMESTAMP '2025-10-16 15:20:00', 250);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (5, 7, 'Answer 7', 'Y', TIMESTAMP '2025-10-16 12:10:00', 10);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (5, 8, 'Wrong answer', 'N', TIMESTAMP '2025-10-16 16:00:00', 0);

INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (1, 9, 'Answer 9', 'Y', TIMESTAMP '2026-05-09 10:35:00', 50);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (1, 10, 'Answer 10', 'Y', TIMESTAMP '2026-05-09 12:15:00', 100);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (2, 9, 'Wrong answer', 'N', TIMESTAMP '2026-05-09 11:00:00', 0);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (2, 10, 'Wrong answer', 'N', TIMESTAMP '2026-05-09 13:40:00', 0);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (3, 9, 'Answer 9', 'Y', TIMESTAMP '2026-05-09 10:50:00', 50);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (3, 10, 'Answer 10', 'Y', TIMESTAMP '2026-05-09 14:05:00', 100);

INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (3, 11, 'Answer 11', 'Y', TIMESTAMP '2026-09-19 10:25:00', 25);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (3, 12, 'Wrong answer', 'N', TIMESTAMP '2026-09-19 13:00:00', 0);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (4, 11, 'Answer 11', 'Y', TIMESTAMP '2026-09-19 10:40:00', 25);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (4, 12, 'Answer 12', 'Y', TIMESTAMP '2026-09-19 14:30:00', 250);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (5, 11, 'Wrong answer', 'N', TIMESTAMP '2026-09-19 11:05:00', 0);
INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, answered_at, points_awarded)
VALUES (5, 12, 'Answer 12', 'Y', TIMESTAMP '2026-09-19 15:10:00', 250);


COMMIT;
