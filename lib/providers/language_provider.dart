import 'package:flutter/material.dart';

class LanguageProvider extends ChangeNotifier {
  String _currentLanguage = 'UZB'; // Default language

  String get currentLanguage => _currentLanguage;

  void changeLanguage(String languageCode) {
    _currentLanguage = languageCode;
    notifyListeners();
  }

  String translate(String key) {
    final translations = {
      'UZB': _uzbek,
      'ENG': _english,
      'RUS': _russian,
    };

    return translations[_currentLanguage]?[key] ?? key;
  }

  // Uzbek translations
  final Map<String, String> _uzbek = {
    // General
    'language': 'Til',
    'logout': 'Chiqish',
    'logout_confirm': 'Tizimdan chiqmoqchimisiz?',
    'cancel': 'Bekor qilish',
    'save': 'Saqlash',
    'add': 'Qo\'shish',
    'edit': 'Tahrirlash',
    'delete': 'O\'chirish',
    'refresh': 'Yangilash',
    'error': 'Xatolik',
    'created': 'Yaratilgan',
    'no_data': 'Ma\'lumot yo\'q',

    // Admin Panel
    'admin_panel': 'Administrator paneli',
    'statistics': 'Statistika',
    'patients': 'Bemorlar',
    'staff': 'Xodimlar',

    // Staff
    'add_staff': 'Xodim qo\'shish',
    'edit_staff': 'Xodimni tahrirlash',
    'delete_staff': 'Xodimni o\'chirish',
    'delete_staff_confirm': 'Ushbu xodimni o\'chirmoqchimisiz',
    'no_staff': 'Xodimlar yo\'q',
    'add_staff_hint': 'Yangi xodim qo\'shing',
    'staff_added_success': 'Xodim muvaffaqiyatli qo\'shildi',
    'staff_updated_success': 'Xodim ma\'lumotlari yangilandi',
    'staff_deleted_success': 'Xodim o\'chirildi',

    // Roles
    'role': 'Lavozim',
    'doctor': 'Shifokor',
    'doctors': 'Shifokorlar',
    'receptionist': 'Resepsionist',
    'receptionists': 'Resepsionistlar',
    'pharmacist': 'Dorixona xodimi',
    'pharmacists': 'Dorixona xodimlari',
    'laborant': 'Laborant',
    'laborants': 'Laborantlar',

    // User fields
    'name': 'Ism',
    'surname': 'Familiya',
    'email': 'Email',
    'password': 'Parol',
    'password_min_length': 'Kamida 6 ta belgi',
    'name_required': 'Ism kiritilishi shart',
    'invalid_email': 'Noto\'g\'ri email',

    // Statistics
    'today': 'Bugun',
    'week': 'Hafta',
    'month': 'Oy',
    'today_stats': 'Bugungi statistika',
    'week_stats': 'Haftalik statistika',
    'month_stats': 'Oylik statistika',
    'this_week': 'Bu hafta',
    'this_month': 'Bu oy',
    'total_patients': 'Jami bemorlar',
    'total_revenue': 'Jami daromad',
    'paid': 'To\'langan',
    'unpaid': 'To\'lanmagan',
    'waiting': 'Kutilmoqda',
    'completed': 'Tugallangan',
    'all': 'Barchasi',
    'doctor_statistics': 'Shifokorlar statistikasi',
    'recent_patients': 'So\'nggi bemorlar',
    'patients_not_found': 'Bemorlar topilmadi',
    'period_statistics': 'Davr bo\'yicha statistika',
  };

  // English translations
  final Map<String, String> _english = {
    // General
    'language': 'Language',
    'logout': 'Logout',
    'logout_confirm': 'Are you sure you want to logout?',
    'cancel': 'Cancel',
    'save': 'Save',
    'add': 'Add',
    'edit': 'Edit',
    'delete': 'Delete',
    'refresh': 'Refresh',
    'error': 'Error',
    'created': 'Created',
    'no_data': 'No data',

    // Admin Panel
    'admin_panel': 'Admin Panel',
    'statistics': 'Statistics',
    'patients': 'Patients',
    'staff': 'Staff',

    // Staff
    'add_staff': 'Add Staff',
    'edit_staff': 'Edit Staff',
    'delete_staff': 'Delete Staff',
    'delete_staff_confirm': 'Do you want to delete this staff member',
    'no_staff': 'No staff',
    'add_staff_hint': 'Add new staff member',
    'staff_added_success': 'Staff member added successfully',
    'staff_updated_success': 'Staff member updated successfully',
    'staff_deleted_success': 'Staff member deleted',

    // Roles
    'role': 'Role',
    'doctor': 'Doctor',
    'doctors': 'Doctors',
    'receptionist': 'Receptionist',
    'receptionists': 'Receptionists',
    'pharmacist': 'Pharmacist',
    'pharmacists': 'Pharmacists',
    'laborant': 'Laboratory Technician',
    'laborants': 'Laboratory Technicians',

    // User fields
    'name': 'Name',
    'surname': 'Surname',
    'email': 'Email',
    'password': 'Password',
    'password_min_length': 'At least 6 characters',
    'name_required': 'Name is required',
    'invalid_email': 'Invalid email',

    // Statistics
    'today': 'Today',
    'week': 'Week',
    'month': 'Month',
    'today_stats': 'Today\'s Statistics',
    'week_stats': 'Weekly Statistics',
    'month_stats': 'Monthly Statistics',
    'this_week': 'This week',
    'this_month': 'This month',
    'total_patients': 'Total Patients',
    'total_revenue': 'Total Revenue',
    'paid': 'Paid',
    'unpaid': 'Unpaid',
    'waiting': 'Waiting',
    'completed': 'Completed',
    'all': 'All',
    'doctor_statistics': 'Doctor Statistics',
    'recent_patients': 'Recent Patients',
    'patients_not_found': 'No patients found',
    'period_statistics': 'Period Statistics',
  };

  // Russian translations
  final Map<String, String> _russian = {
    // General
    'language': 'Язык',
    'logout': 'Выйти',
    'logout_confirm': 'Вы уверены, что хотите выйти?',
    'cancel': 'Отмена',
    'save': 'Сохранить',
    'add': 'Добавить',
    'edit': 'Редактировать',
    'delete': 'Удалить',
    'refresh': 'Обновить',
    'error': 'Ошибка',
    'created': 'Создано',
    'no_data': 'Нет данных',

    // Admin Panel
    'admin_panel': 'Панель администратора',
    'statistics': 'Статистика',
    'patients': 'Пациенты',
    'staff': 'Персонал',

    // Staff
    'add_staff': 'Добавить сотрудника',
    'edit_staff': 'Редактировать сотрудника',
    'delete_staff': 'Удалить сотрудника',
    'delete_staff_confirm': 'Вы хотите удалить этого сотрудника',
    'no_staff': 'Нет сотрудников',
    'add_staff_hint': 'Добавить нового сотрудника',
    'staff_added_success': 'Сотрудник успешно добавлен',
    'staff_updated_success': 'Данные сотрудника обновлены',
    'staff_deleted_success': 'Сотрудник удален',

    // Roles
    'role': 'Должность',
    'doctor': 'Врач',
    'doctors': 'Врачи',
    'receptionist': 'Регистратор',
    'receptionists': 'Регистраторы',
    'pharmacist': 'Фармацевт',
    'pharmacists': 'Фармацевты',
    'laborant': 'Лаборант',
    'laborants': 'Лаборанты',

    // User fields
    'name': 'Имя',
    'surname': 'Фамилия',
    'email': 'Email',
    'password': 'Пароль',
    'password_min_length': 'Минимум 6 символов',
    'name_required': 'Имя обязательно',
    'invalid_email': 'Неверный email',

    // Statistics
    'today': 'Сегодня',
    'week': 'Неделя',
    'month': 'Месяц',
    'today_stats': 'Статистика за сегодня',
    'week_stats': 'Статистика за неделю',
    'month_stats': 'Статистика за месяц',
    'this_week': 'На этой неделе',
    'this_month': 'В этом месяце',
    'total_patients': 'Всего пациентов',
    'total_revenue': 'Общий доход',
    'paid': 'Оплачено',
    'unpaid': 'Не оплачено',
    'waiting': 'Ожидание',
    'completed': 'Завершено',
    'all': 'Все',
    'doctor_statistics': 'Статистика врачей',
    'recent_patients': 'Последние пациенты',
    'patients_not_found': 'Пациенты не найдены',
    'period_statistics': 'Статистика по периодам',
  };
}
