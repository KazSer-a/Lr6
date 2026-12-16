#include <libpq-fe.h>

#include <algorithm>
#include <array>
#include <fstream>
#include <iostream>
#include <iterator>
#include <memory>
#include <stdexcept>
#include <string>
#include <vector>

#ifdef _WIN32
#define NOMINMAX
#include <windows.h>
#endif

struct Command {
    const char* title;
    const char* file;
    std::vector<const char*> prompts;
    const char* emptyMessage = "Записей нет.";
};

const std::array<Command, 10> commands{{
    {"Список поголовья", "01.sql", {}},
    {"Карточка и родители", "02.sql", {"Бирка"}},
    {"История случек свиноматки", "03.sql", {"Бирка свиноматки"}},
    {"Случки без зарегистрированного опороса", "04.sql", {}},
    {"Поголовье по породам", "05.sql", {}},
    {"Продуктивность свиноматок", "06.sql", {"Минимум опоросов"}},
    {"Зарегистрировать животное", "07.sql",
     {"Бирка", "Порода", "Пол (F или M)", "Дата рождения (ГГГГ-ММ-ДД)",
      "Номер помёта (Enter, если неизвестен)"},
     "Проверьте породу, пол, номер помёта и дату рождения."},
    {"Случки по операторам за период", "08.sql",
     {"Начало (ГГГГ-ММ-ДД)", "Конец (ГГГГ-ММ-ДД)"},
     "Проверьте порядок дат или наличие операторов."},
    {"Зарегистрировать случку", "09.sql",
     {"Бирка свиноматки", "Бирка хряка", "ID оператора", "Дата случки (ГГГГ-ММ-ДД)"},
     "Проверьте бирки, пол животных, ID оператора и дату случки."},
    {"Зарегистрировать опорос", "10.sql",
     {"Номер случки", "Дата опороса (ГГГГ-ММ-ДД)", "Живых", "Мертворождённых"},
     "Проверьте номер случки и дату опороса."}
}};

std::string readQuery(const char* file) {
    std::ifstream input(std::string("queries/") + file, std::ios::binary);
    if (!input) {
        throw std::runtime_error(std::string("Не удалось открыть queries/") + file);
    }
    return {std::istreambuf_iterator<char>(input), std::istreambuf_iterator<char>()};
}

std::size_t textWidth(const std::string& value) {
    // Продолжение UTF-8 символа не занимает отдельную позицию в таблице.
    return std::count_if(value.begin(), value.end(), [](unsigned char byte) {
        return (byte & 0xC0) != 0x80;
    });
}

void printResult(PGresult* result, const char* emptyMessage) {
    const int rows = PQntuples(result);
    const int columns = PQnfields(result);
    if (rows == 0) {
        std::cout << emptyMessage << '\n';
        return;
    }

    auto cell = [&](int row, int column) -> std::string {
        if (row < 0) {
            return PQfname(result, column);
        }
        if (PQgetisnull(result, row, column)) {
            return "—";
        }
        return PQgetvalue(result, row, column);
    };

    std::vector<std::size_t> widths(columns);
    for (int row = -1; row < rows; ++row) {
        for (int col = 0; col < columns; ++col) {
            widths[col] = std::max(widths[col], textWidth(cell(row, col)));
        }
    }

    for (int row = -1; row < rows; ++row) {
        for (int col = 0; col < columns; ++col) {
            const std::string value = cell(row, col);
            std::cout << value;
            if (col + 1 < columns) {
                std::cout << std::string(widths[col] - textWidth(value), ' ') << " | ";
            }
        }
        std::cout << '\n';
    }
}

bool execute(PGconn* connection, const Command& command) {
    std::vector<std::string> values(command.prompts.size());
    std::vector<const char*> parameters;
    for (std::size_t i = 0; i < values.size(); ++i) {
        std::cout << command.prompts[i] << ": ";
        if (!std::getline(std::cin, values[i])) {
            return false;
        }
        parameters.push_back(values[i].c_str());
    }

    const std::string sql = readQuery(command.file);
    using Result = std::unique_ptr<PGresult, decltype(&PQclear)>;
    Result result(PQexecParams(connection, sql.c_str(),
                               static_cast<int>(parameters.size()), nullptr,
                               parameters.data(), nullptr, nullptr, 0), PQclear);

    if (result && PQresultStatus(result.get()) == PGRES_TUPLES_OK) {
        printResult(result.get(), command.emptyMessage);
    } else {
        const char* error = result ? PQresultErrorMessage(result.get())
                                   : PQerrorMessage(connection);
        std::cerr << "Ошибка запроса: " << error << '\n';
    }
    return true;
}

int main() {
#ifdef _WIN32
    SetConsoleCP(CP_UTF8);
    SetConsoleOutputCP(CP_UTF8);
#endif

    using Connection = std::unique_ptr<PGconn, decltype(&PQfinish)>;
    Connection connection(PQconnectdb("connect_timeout=5"), PQfinish);
    if (!connection) {
        std::cerr << "Не удалось создать подключение.\n";
        return 1;
    }
    if (PQstatus(connection.get()) != CONNECTION_OK ||
        PQsetClientEncoding(connection.get(), "UTF8") != 0) {
        std::cerr << "Ошибка подключения: " << PQerrorMessage(connection.get()) << '\n';
        return 1;
    }

    std::cout << "Племенной учёт свинокомплекса\n";
    for (std::size_t i = 0; i < commands.size(); ++i) {
        std::cout << i + 1 << ". " << commands[i].title << '\n';
    }
    std::cout << "0. Выход\n";

    std::string choice;
    while (std::cout << "\nКоманда: " && std::getline(std::cin, choice)) {
        if (choice == "0") {
            break;
        }
        auto command = commands.begin();
        while (command != commands.end() &&
               choice != std::to_string(command - commands.begin() + 1)) {
            ++command;
        }
        if (command == commands.end()) {
            std::cout << "Введите номер от 0 до 10.\n";
            continue;
        }
        try {
            if (!execute(connection.get(), *command)) {
                break;
            }
        } catch (const std::runtime_error& error) {
            std::cerr << error.what() << '\n';
        }
    }
}
