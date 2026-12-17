package com.treasure.backend;

import java.sql.Timestamp;
import java.util.List;
import java.util.Map;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api")
@CrossOrigin(origins = "http://localhost:5173")
public class ApiController {
    private final JdbcTemplate jdbc;

    public ApiController(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @GetMapping("/options")
    public Map<String, List<Map<String, Object>>> options() {
        return Map.of(
            "teams", options("SELECT team_id, team_name FROM treasure_oltp.teams ORDER BY team_id"),
            "roles", options("SELECT role_id, role_name FROM treasure_oltp.roles ORDER BY role_id"),
            "events", options("SELECT event_id, event_name FROM treasure_oltp.events ORDER BY event_id"),
            "locations", options("SELECT location_id, location_name FROM treasure_oltp.locations ORDER BY location_id"),
            "difficulties", options("SELECT difficulty_id, level_name FROM treasure_oltp.difficulty_levels ORDER BY difficulty_id"),
            "categories", options("SELECT category_id, category_name FROM treasure_oltp.categories ORDER BY category_id"),
            "questions", options("SELECT question_id, question_text FROM treasure_oltp.questions ORDER BY question_id"),
            "hints", options("SELECT hint_id, hint_text FROM treasure_oltp.hints ORDER BY hint_id"),
            "countries", options("SELECT country_id, country_name FROM treasure_oltp.countries ORDER BY country_id"),
            "cities", options("SELECT city_id, city_name FROM treasure_oltp.cities ORDER BY city_id")
        );
    }

    private List<Map<String, Object>> options(String sql) {
        return jdbc.query(sql, (row, number) -> Map.of(
            "value", row.getInt(1),
            "label", row.getString(2)
        ));
    }

    @PostMapping("/oltp/{entity}")
    public Map<String, String> insertData(@PathVariable String entity, @RequestBody Map<String, Object> data) {
        int count;

        switch (entity) {
            case "countries":
                count = jdbc.update("INSERT INTO treasure_oltp.countries (country_name, iso_code) VALUES (?, ?)", data.get("countryName"), data.get("isoCode"));
                break;
            case "cities":
                count = jdbc.update("INSERT INTO treasure_oltp.cities (country_id, city_name) VALUES (?, ?)", toInt(data.get("countryId")), data.get("cityName"));
                break;
            case "locations":
                count = jdbc.update("INSERT INTO treasure_oltp.locations (city_id, location_name, address, latitude, longitude) VALUES (?, ?, ?, ?, ?)", toInt(data.get("cityId")), data.get("locationName"), data.get("address"), toDouble(data.get("latitude")), toDouble(data.get("longitude")));
                break;
            case "roles":
                count = jdbc.update("INSERT INTO treasure_oltp.roles (role_name) VALUES (?)", data.get("roleName"));
                break;
            case "teams":
                count = jdbc.update("INSERT INTO treasure_oltp.teams (team_name) VALUES (?)", data.get("teamName"));
                break;
            case "users":
                count = jdbc.update("INSERT INTO treasure_oltp.users (role_id, team_id, username, email, password_hash) VALUES (?, ?, ?, ?, ?)", toInt(data.get("roleId")), emptyInt(data.get("teamId")), data.get("username"), data.get("email"), data.get("passwordHash"));
                break;
            case "events":
                count = jdbc.update("INSERT INTO treasure_oltp.events (event_name, description, start_time, end_time) VALUES (?, ?, ?, ?)", data.get("eventName"), data.get("description"), timestamp(data.get("startTime")), timestamp(data.get("endTime")));
                break;
            case "categories":
                count = jdbc.update("INSERT INTO treasure_oltp.categories (category_name) VALUES (?)", data.get("categoryName"));
                break;
            case "difficulties":
                count = jdbc.update("INSERT INTO treasure_oltp.difficulty_levels (level_name, base_points) VALUES (?, ?)", data.get("levelName"), toInt(data.get("basePoints")));
                break;
            case "questions":
                count = jdbc.update("INSERT INTO treasure_oltp.questions (event_id, location_id, difficulty_id, category_id, question_text, correct_answer) VALUES (?, ?, ?, ?, ?, ?)", toInt(data.get("eventId")), toInt(data.get("locationId")), toInt(data.get("difficultyId")), toInt(data.get("categoryId")), data.get("questionText"), data.get("correctAnswer"));
                break;
            case "hints":
                count = jdbc.update("INSERT INTO treasure_oltp.hints (question_id, hint_text, penalty_percent) VALUES (?, ?, ?)", toInt(data.get("questionId")), data.get("hintText"), toDouble(data.get("penaltyPercent")));
                break;
            case "participations":
                count = jdbc.update("INSERT INTO treasure_oltp.participations (team_id, event_id) VALUES (?, ?)", toInt(data.get("teamId")), toInt(data.get("eventId")));
                break;
            case "hintUsages":
                count = jdbc.update("INSERT INTO treasure_oltp.hint_usages (team_id, hint_id, points_deducted) VALUES (?, ?, ?)", toInt(data.get("teamId")), toInt(data.get("hintId")), toInt(data.get("pointsDeducted")));
                break;
            case "answers":
                count = jdbc.update("INSERT INTO treasure_oltp.team_answers (team_id, question_id, given_answer, is_correct, points_awarded) VALUES (?, ?, ?, ?, ?)", toInt(data.get("teamId")), toInt(data.get("questionId")), data.get("givenAnswer"), data.get("isCorrect"), toInt(data.get("pointsAwarded")));
                break;
            default:
                throw new IllegalArgumentException("Unknown table");
        }

        if (count != 1) throw new RuntimeException("Insert failed");
        return Map.of("message", "Saved successfully");
    }

    @PostMapping("/etl/run")
    public Map<String, String> runEtl() {
        jdbc.execute("BEGIN treasure_dw.run_etl; END;");
        return Map.of("message", "Data warehouse updated");
    }

    @GetMapping("/reports")
    public Map<String, Object> reports() {
        List<Map<String, Object>> monthly = jdbc.queryForList("SELECT d.month_key, COUNT(*) AS total_answers, SUM(f.is_correct) AS correct_answers, ROUND(100 * AVG(f.is_correct), 2) AS correct_rate FROM treasure_dw.fact_answers f JOIN treasure_dw.dim_date d ON d.date_key = f.date_key GROUP BY d.month_key ORDER BY d.month_key");
        List<Map<String, Object>> category = jdbc.queryForList("SELECT df.level_name, COUNT(*) AS total_answers, ROUND(100 * AVG(f.is_correct), 2) AS correct_rate FROM treasure_dw.fact_answers f JOIN treasure_dw.dim_difficulty df ON df.difficulty_key = f.difficulty_key GROUP BY df.level_name, df.base_points ORDER BY df.base_points");
        List<Map<String, Object>> hints = jdbc.queryForList("SELECT df.level_name, CASE WHEN f.hints_used > 0 THEN 'WITH HINTS' ELSE 'NO HINTS' END AS hint_group, COUNT(*) AS total_answers, ROUND(100 * AVG(f.is_correct), 2) AS correct_rate FROM treasure_dw.fact_answers f JOIN treasure_dw.dim_difficulty df ON df.difficulty_key = f.difficulty_key GROUP BY df.level_name, df.base_points, CASE WHEN f.hints_used > 0 THEN 'WITH HINTS' ELSE 'NO HINTS' END ORDER BY df.base_points, hint_group");
        List<Map<String, Object>> teams = jdbc.queryForList("SELECT team_name, net_points FROM (SELECT t.team_name, SUM(f.net_points) AS net_points, RANK() OVER (ORDER BY SUM(f.net_points) DESC) AS team_rank FROM treasure_dw.fact_answers f JOIN treasure_dw.dim_team t ON t.team_key = f.team_key GROUP BY t.team_key, t.team_name) WHERE team_rank <= 5 ORDER BY team_rank");
        List<Map<String, Object>> teamsize = jdbc.queryForList("SELECT t.size_band, COUNT(DISTINCT f.team_key || '-' || f.event_key) AS participations FROM treasure_dw.fact_answers f JOIN treasure_dw.dim_team t ON t.team_key = f.team_key GROUP BY t.size_band ORDER BY CASE t.size_band WHEN 'SOLO' THEN 1 WHEN 'SMALL' THEN 2 ELSE 3 END");
        Map<String, Object> summary = jdbc.queryForMap("SELECT (SELECT COUNT(*) FROM treasure_dw.fact_answers) AS total_answers, (SELECT COUNT(*) FROM treasure_dw.dim_team) AS team_count, (SELECT COUNT(*) FROM treasure_dw.dim_event) AS event_count, ROUND(100 * AVG(is_correct), 2) AS correct_rate FROM treasure_dw.fact_answers");

        return Map.of("monthly", monthly, "category", category, "hints", hints, "teams", teams, "teamsize", teamsize, "summary", summary);
    }

    private Integer toInt(Object value) {
        return value == null ? null : Integer.parseInt(value.toString());
    }

    private Integer emptyInt(Object value) {
        return value == null || value.toString().isEmpty() ? null : toInt(value);
    }

    private Double toDouble(Object value) {
        return value == null ? null : Double.parseDouble(value.toString());
    }

    private Timestamp timestamp(Object value) {
        return value == null ? null : Timestamp.valueOf(value.toString().replace('T', ' ') + (value.toString().length() == 16 ? ":00" : ""));
    }
}
