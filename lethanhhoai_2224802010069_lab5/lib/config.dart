// Chạy trên Chrome/Web: dùng localhost
// Chạy trên Android Emulator: đổi thành 10.0.2.2
// Chạy trên điện thoại thật: đổi thành IP LAN (vd: 192.168.1.249)
const String _baseUrl = "http://localhost:3000";

// User
const String login        = "$_baseUrl/api/user/login";
const String registration = "$_baseUrl/api/user/registration";

// Todo
const String addtodo     = "$_baseUrl/api/todo/createToDo";
const String getToDoList = "$_baseUrl/api/todo/getUserTodoList";
const String deleteTodo  = "$_baseUrl/api/todo/deleteTodo";
