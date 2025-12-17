abstract class AppStrings {
  const AppStrings._();

  // General
  static const String appTitle = 'Travel Journal';
  static const String emailLabel = 'Email';
  static const String passwordLabel = 'Пароль';
  static const String requiredFieldNotice = '*обов\'язкове поле';

  // Login Screen
  static const String loginTitle = 'Вхід';
  static const String loginSubtitle = 'Ваші подорожі та незабутні спогади';
  static const String loginEmailHint = 'example@email.com';
  static const String loginPasswordHint = '********';
  static const String forgotPasswordButton = 'Забули пароль?';
  static const String loginButton = 'Увійти';
  static const String noAccountPrompt = 'Немає акаунту? ';
  static const String registerButton = 'Зареєструватися';

  // Register Screen
  static const String registerTitle = 'Реєстрація';
  static const String createAccountTitle = 'Створити акаунт';
  static const String createAccountSubtitle = 'Заповніть дані для реєстрації';
  static const String nameLabel = 'Ім\'я';
  static const String nameHint = 'Іван Петренко';
  static const String registerPasswordHint = 'Мінімум 8 символів';
  static const String confirmPasswordLabel = 'Підтвердження пароля';
  static const String confirmPasswordHint = 'Повторіть пароль';
  static const String termsPart1 = 'Я погоджуюсь з ';
  static const String termsPart2 = 'Умовами використання';
  static const String termsPart3 = ' та ';
  static const String termsPart4 = 'Політикою конфіденційності';
  static const String createAccountButton = 'Зареєструватися';
  static const String alreadyHaveAccountPrompt = 'Вже є акаунт? ';
  static const String loginButtonRegisterScreen = 'Увійти';
  
  // Google Sign In
  static const String signInWithGoogle = 'Увійти через Google';
}

abstract class AppValidationStrings {
  const AppValidationStrings._();

  static const String emailEmpty = 'Будь ласка, введіть ваш email';
  static const String emailInvalid = 'Введіть коректний email';

  static const String passwordEmpty = 'Будь ласка, введіть ваш пароль';
  static const String passwordShort = 'Пароль має бути не менше 6 символів';

  static const String nameEmpty = 'Будь ласка, введіть ваше ім\'я';

  static const String confirmPasswordEmpty = 'Будь ласка, повторіть пароль';
  static const String passwordsDoNotMatch = 'Паролі не співпадають';

  static const String emailAlreadyInUse = 'Цей email вже зареєстровано';
  static const String weakPassword = 'Пароль занадто слабкий';
  static const String unknownError = 'Виникла невідома помилка';
  static const String agreeToTerms = 'Будь ласка, погодьтеся з Умовами';
  static const String invalidCredentials = 'Неправильний email або пароль';
}