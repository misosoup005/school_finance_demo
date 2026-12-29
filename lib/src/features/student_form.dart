part of 'home_shell.dart';

Future<void> showStudentDialog(
  BuildContext context,
  FinanceRepository repository, {
  Student? student,
}) {
  final id = TextEditingController(text: student?.id ?? '');
  final name = TextEditingController(text: student?.name ?? '');
  final grade = TextEditingController(text: student?.grade ?? '');
  final monthlyFee = TextEditingController(
    text: student == null ? '' : student.grossMonthlyTuition.toStringAsFixed(0),
  );
  final academicYear = TextEditingController(
    text: student?.academicYear ?? academicYearFor(DateTime.now()),
  );
  final feeStartMonth = TextEditingController(
    text: feeMonthLabel(student?.feeStartMonth ?? defaultFeeStartMonth()),
  );
  final feeEndMonth = TextEditingController(
    text: feeMonthLabel(student?.feeEndMonth ?? defaultFeeEndMonth()),
  );
  final monthlyHostelFee = TextEditingController(
    text: student == null
        ? ''
        : (student.annualHostelFee / student.feeBillingMonths).toStringAsFixed(
            0,
          ),
  );
  final discount = TextEditingController(
    text: student?.discountPercent.toStringAsFixed(0) ?? '0',
  );
  final guardian = TextEditingController(text: student?.guardianName ?? '');
  final phone = TextEditingController(text: student?.phone ?? '');
  final dateOfBirth = TextEditingController(
    text: student?.dateOfBirth == null
        ? ''
        : student!.dateOfBirth!.toIso8601String().split('T').first,
  );
  final address = TextEditingController(text: student?.address ?? '');
  final remark = TextEditingController(text: student?.remark ?? '');
  var isHostelResident = student?.isHostelResident ?? false;
  var attendanceType = student?.attendanceType ?? StudentAttendanceType.fullDay;
  var feeMonthsManuallyEdited = student != null;
  String? validationMessage;

  void applyClassFeeMonthsIfAutomatic() {
    if (feeMonthsManuallyEdited) return;
    feeStartMonth.text = feeMonthLabel(
      defaultFeeStartMonthForClass(grade.text, academicYear: academicYear.text),
    );
    feeEndMonth.text = feeMonthLabel(
      defaultFeeEndMonthForClass(grade.text, academicYear: academicYear.text),
    );
  }

  return showDialog(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        title: Text(student == null ? 'Add Student' : 'Edit Student'),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: id,
                  enabled: student == null,
                  decoration: const InputDecoration(labelText: 'Student ID'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Student name'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: grade,
                  onChanged: (_) {
                    setDialogState(applyClassFeeMonthsIfAutomatic);
                  },
                  decoration: const InputDecoration(labelText: 'Grade / class'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: monthlyFee,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Monthly school fee',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<StudentAttendanceType>(
                  initialValue: attendanceType,
                  decoration: const InputDecoration(
                    labelText: 'Attendance type',
                    prefixIcon: Icon(Icons.schedule_outlined),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: StudentAttendanceType.fullDay,
                      child: Text('Full day — 100% revenue'),
                    ),
                    DropdownMenuItem(
                      value: StudentAttendanceType.partTime,
                      child: Text('Part time — 40% revenue'),
                    ),
                  ],
                  onChanged: (value) => setDialogState(
                    () =>
                        attendanceType = value ?? StudentAttendanceType.fullDay,
                  ),
                ),
                const SizedBox(height: 8),
                if (attendanceType == StudentAttendanceType.partTime)
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'The full payment is recorded, but only 40% is recognized as revenue.',
                    ),
                  ),
                const SizedBox(height: 12),
                TextField(
                  controller: academicYear,
                  onChanged: (_) {
                    setDialogState(applyClassFeeMonthsIfAutomatic);
                  },
                  decoration: const InputDecoration(
                    labelText: 'Academic year',
                    hintText: '2026-2027',
                    prefixIcon: Icon(Icons.school_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: feeStartMonth,
                        onChanged: (_) => feeMonthsManuallyEdited = true,
                        decoration: const InputDecoration(
                          labelText: 'Start month',
                          hintText: 'YYYY-MM',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: feeEndMonth,
                        onChanged: (_) => feeMonthsManuallyEdited = true,
                        decoration: const InputDecoration(
                          labelText: 'End month',
                          hintText: 'YYYY-MM',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: discount,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Fee discount %',
                    prefixIcon: Icon(Icons.percent),
                  ),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('School hostel resident'),
                  subtitle: const Text(
                    'Enable this student to record hostel fees in terms',
                  ),
                  value: isHostelResident,
                  onChanged: (value) =>
                      setDialogState(() => isHostelResident = value),
                ),
                if (isHostelResident) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: monthlyHostelFee,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Monthly hostel fee',
                      prefixIcon: Icon(Icons.apartment_outlined),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: guardian,
                  decoration: const InputDecoration(labelText: 'Guardian name'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: dateOfBirth,
                  decoration: const InputDecoration(
                    labelText: 'Date of birth',
                    hintText: 'YYYY-MM-DD',
                    prefixIcon: Icon(Icons.cake_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: address,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Address',
                    prefixIcon: Icon(Icons.home_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: remark,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Remark',
                    prefixIcon: Icon(Icons.notes_outlined),
                  ),
                ),
                if (validationMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xffffebe8),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xffffb4aa)),
                    ),
                    child: Text(
                      validationMessage!,
                      style: const TextStyle(color: Color(0xff9f2d20)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              double? number(String value) =>
                  double.tryParse(value.replaceAll(',', '').trim());
              final fee = number(monthlyFee.text);
              final hostelFee = number(monthlyHostelFee.text) ?? 0;
              final feeDiscount = number(discount.text) ?? 0;
              final startMonth = parseFeeMonth(feeStartMonth.text);
              final endMonth = parseFeeMonth(feeEndMonth.text);
              final dobText = dateOfBirth.text.trim();
              final dob = dobText.isEmpty ? null : DateTime.tryParse(dobText);
              String? error;
              if (id.text.trim().isEmpty) {
                error = 'Student ID is required.';
              } else if (name.text.trim().isEmpty) {
                error = 'Student name is required.';
              } else if (grade.text.trim().isEmpty) {
                error = 'Grade or class is required.';
              } else if (fee == null || fee < 0) {
                error = 'Monthly school fee must be a valid amount.';
              } else if (academicYear.text.trim().isEmpty) {
                error = 'Academic year is required.';
              } else if (startMonth == null) {
                error = 'Start month must use YYYY-MM.';
              } else if (endMonth == null) {
                error = 'End month must use YYYY-MM.';
              } else if (feeMonthCountBetween(startMonth, endMonth) <= 0) {
                error = 'End month must be after start month.';
              } else if (hostelFee < 0) {
                error = 'Monthly hostel fee cannot be negative.';
              } else if (isHostelResident && hostelFee <= 0) {
                error = 'Enter a monthly hostel fee for this hostel student.';
              } else if (feeDiscount < 0 || feeDiscount > 100) {
                error = 'Fee discount must be between 0 and 100 percent.';
              } else if (dobText.isNotEmpty && dob == null) {
                error = 'Date of birth must use YYYY-MM-DD.';
              }
              if (error != null) {
                setDialogState(() => validationMessage = error);
                return;
              }
              final validFee = fee!;
              setDialogState(() => validationMessage = null);
              try {
                if (student == null) {
                  await repository.addStudent(
                    studentId: id.text.trim(),
                    name: name.text.trim(),
                    grade: grade.text.trim(),
                    monthlyTuition: validFee,
                    guardianName: guardian.text.trim(),
                    phone: phone.text.trim(),
                    discountPercent: feeDiscount,
                    academicYear: academicYear.text.trim(),
                    feeStartMonth: startMonth,
                    feeEndMonth: endMonth,
                    dateOfBirth: dob,
                    address: address.text.trim(),
                    remark: remark.text.trim(),
                    isHostelResident: isHostelResident,
                    monthlyHostelFee: hostelFee,
                    attendanceType: attendanceType,
                  );
                } else {
                  await repository.updateStudent(
                    studentId: student.id,
                    name: name.text.trim(),
                    grade: grade.text.trim(),
                    monthlyTuition: validFee,
                    guardianName: guardian.text.trim(),
                    phone: phone.text.trim(),
                    discountPercent: feeDiscount,
                    academicYear: academicYear.text.trim(),
                    feeStartMonth: startMonth,
                    feeEndMonth: endMonth,
                    dateOfBirth: dob,
                    address: address.text.trim(),
                    remark: remark.text.trim(),
                    isHostelResident: isHostelResident,
                    monthlyHostelFee: hostelFee,
                    attendanceType: attendanceType,
                  );
                }
                if (context.mounted) Navigator.pop(context);
              } catch (error) {
                if (context.mounted) showErrorMessage(context, error);
              }
            },
            child: Text(student == null ? 'Add Student' : 'Save Changes'),
          ),
        ],
      ),
    ),
  );
}
