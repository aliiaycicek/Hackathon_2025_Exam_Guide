import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:exam_guide/core/theme/app_theme.dart';
import 'package:exam_guide/features/study/presentation/bloc/subject_progress_bloc.dart';
import 'package:exam_guide/features/study/presentation/bloc/subject_progress_event.dart';
import 'package:exam_guide/features/study/presentation/bloc/subject_progress_state.dart';
import 'package:exam_guide/features/study/presentation/widgets/subject_progress_card.dart';

class SubjectProgressScreen extends StatelessWidget {
  const SubjectProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SubjectProgressBloc()..add(LoadSubjectProgress()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Konu İlerlemesi'),
          backgroundColor: AppTheme.primaryColor,
        ),
        body: BlocBuilder<SubjectProgressBloc, SubjectProgressState>(
          builder: (context, state) {
            if (state is SubjectProgressLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is SubjectProgressLoaded) {
              return _buildSubjectList(context, state);
            } else if (state is SubjectProgressError) {
              return Center(child: Text(state.message, style: AppTheme.bodyStyle));
            } else {
              return const Center(child: Text('Konu ilerlemesi yüklenemedi.', style: AppTheme.bodyStyle));
            }
          },
        ),
      ),
    );
  }

  Widget _buildSubjectList(BuildContext context, SubjectProgressLoaded state) {
    final subjects = state.subjectProgress.keys.toList();

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: subjects.length,
      itemBuilder: (context, index) {
        final subject = subjects[index];
        final progress = state.subjectProgress[subject] ?? 0.0;
        
        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: SubjectProgressCard(
            subject: subject,
            progress: progress,
            onUpdateProgress: (newProgress) {
              context.read<SubjectProgressBloc>().add(
                UpdateSubjectProgress(
                  subject: subject,
                  percentage: newProgress,
                ),
              );
            },
          ),
        );
      },
    );
  }
}