import '../models/task.dart';
import '../models/user_model.dart';

// Dummy Users
final List<User> dummyUsers = [
  User(
    id: 'user_1',
    name: 'Sachin',
    email: 'sachin@gmail.com',
    phoneNumber: '+1234567890',
    address: '123 Main St, City',
  ),
  User(
    id: 'user_2',
    name: 'John Doe',
    email: 'john@example.com',
    phoneNumber: '+1234567891',
    address: '456 Oak Ave, Town',
  ),
  User(
    id: 'user_3',
    name: 'Jane Smith',
    email: 'jane@example.com',
    phoneNumber: '+1234567892',
    address: '789 Pine Rd, Village',
  ),
];

// Dummy Tasks
final List<Task> dummyTasks = [
  Task(
    id: 'task_1',
    title: 'Application Programming - Prof. Varun',
    description: 'Application programming is the process of creating software that allows computers to communicate with each other. The key to this communication is the application programming interface (API), which is a set of routines and protocols that allows software to interact with each other.',
    date: DateTime(2024, 6, 23),
    startTime: '10:00',
    endTime: '12:30',
    category: 'Faculty',
    userId: 'user_1',
    activityType: 'Punctuated Activity',
  ),
  Task(
    id: 'task_2',
    title: 'Meeting with Investor - Prof. Vighnesha',
    description: 'Investors will want to see that you have a solid understanding of your financials, including your revenues, expenses, and projections. Be prepared to answer questions about these numbers and have supporting documents on hand.',
    date: DateTime(2024, 8, 24),
    startTime: '10:00',
    endTime: '12:30',
    category: 'Work',
    userId: 'user_1',
    activityType: 'Punctuated Activity',
  ),
  Task(
    id: 'task_3',
    title: 'Sports Meeting - Prof. Dhoni',
    description: 'India captain Mahendra Singh Dhoni has his final chat with the media at the conclusion of the third Test in Melbourne, but gives nothing away about his shock retirement.',
    date: DateTime(2024, 8, 25),
    startTime: '10:00',
    endTime: '12:30',
    category: 'Course',
    userId: 'user_1',
    activityType: 'Punctuated Activity',
  ),
  Task(
    id: 'task_4',
    title: 'Faculty meeting',
    description: 'Monthly faculty meeting to discuss curriculum updates.',
    date: DateTime(2024, 9, 28),
    startTime: '07:00',
    endTime: '08:00',
    category: 'Faculty',
    userId: 'user_1',
  ),
  Task(
    id: 'task_5',
    title: 'Portfolio Management',
    description: 'Review and update investment portfolio.',
    date: DateTime(2024, 9, 28),
    startTime: '08:00',
    endTime: '09:00',
    category: 'Work',
    userId: 'user_1',
  ),
  Task(
    id: 'task_6',
    title: 'Study for the test',
    description: 'Review all course materials for upcoming exam.',
    date: DateTime.now(),
    startTime: '09:00',
    endTime: '11:00',
    category: 'Course',
    userId: 'user_1',
    isCompleted: true,
  ),
  Task(
    id: 'task_7',
    title: 'Call with Clients',
    description: 'Weekly check-in with key clients.',
    date: DateTime.now().add(const Duration(days: 1)),
    startTime: '14:00',
    endTime: '15:00',
    category: 'Work',
    userId: 'user_2',
  ),
];

// Categories
const List<String> taskCategories = [
  'Faculty',
  'Work',
  'Designer',
  'Backend',
  'UI/UX',
  'Design',
  'Library',
  'Course',
  'Frontend',
];
