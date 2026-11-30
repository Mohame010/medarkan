import 'package:flutter/material.dart';
import 'package:medarkan/core/theme/app_spacing.dart';
import 'package:medarkan/core/widgets/app_section_card.dart';
import 'package:medarkan/core/widgets/screen_wrapper.dart';

/// Arabic privacy policy shown inside Med Arkan.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ScreenWrapper(
        appBar: AppBar(title: const Text('سياسة الخصوصية')),
        child: SelectionArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'سياسة الخصوصية لتطبيق ميد أركان',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'آخر تحديث: 26 نوفمبر 2026',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              const _PolicySection(
                title: '1. نطاق السياسة',
                body:
                    'توضح هذه السياسة كيفية تعامل تطبيق ميد أركان مع البيانات عند استخدام خدماته المهنية، مثل فرص العمل في الصيدليات، إدارة الصيدليات، الطلبات العاجلة، الاستشارات المهنية، التحقق من الحسابات، والإشعارات.',
              ),
              const _PolicySection(
                title: '2. البيانات التي قد نجمعها',
                body:
                    'قد نجمع بيانات إنشاء الحساب ووسائل التواصل، والاسم والصفة المهنية وبيانات الملف الشخصي، وبيانات الصيدلية أو الخبرة المهنية، ومحتوى الطلبات والردود والتقديمات. وقد نعالج الصور والمستندات التي تختار رفعها لإتمام التحقق المهني. كما قد نعالج بيانات الجهاز الأساسية وسجلات الأعطال وتفضيلات اللغة والإشعارات لتحسين الأمان والتشغيل.',
              ),
              const _PolicySection(
                title: '3. الكاميرا والملفات والموقع',
                body:
                    'يطلب التطبيق صلاحية الكاميرا أو الوصول إلى الصور والملفات فقط عندما تحتاج إلى التقاط أو اختيار مستند أو صورة ضمن إحدى خدمات التطبيق. وقد نستخدم بيانات الموقع التي تسمح بها لاختيار المحافظة أو المنطقة وعرض المعلومات المهنية الأقرب. يمكنك رفض الصلاحيات من إعدادات جهازك، مع احتمال عدم توافر بعض الوظائف المرتبطة بها.',
              ),
              const _PolicySection(
                title: '4. لماذا نستخدم البيانات؟',
                body:
                    'نستخدم البيانات لإنشاء الحساب وإدارته، وتقديم خدمات التوظيف والتواصل المهني، وتشغيل الطلبات العاجلة والاستشارات المهنية، ومراجعة مستندات التحقق، وإرسال الإشعارات المطلوبة، وحماية الحسابات ومنع إساءة الاستخدام، ومعالجة البلاغات والدعم الفني، والالتزام بالمتطلبات النظامية ذات الصلة.',
              ),
              const _PolicySection(
                title: '5. مشاركة البيانات',
                body:
                    'لا نبيع بياناتك الشخصية. قد تظهر البيانات التي تختار نشرها للمستخدمين ذوي الصلة بالخدمة، مثل بيانات الملف المهني أو تفاصيل طلب مهني. وقد نشارك الحد الأدنى اللازم مع مزودي الاستضافة والتخزين والإشعارات والدعم التقني الذين يعملون نيابةً عنا، أو عندما يقتضي ذلك القانون أو حماية الحقوق والسلامة.',
              ),
              const _PolicySection(
                title: '6. الاحتفاظ والحماية',
                body:
                    'نحتفظ بالبيانات للمدة اللازمة لتشغيل الخدمة وتحقيق الأغراض الموضحة هنا، أو حسب ما تقتضيه المتطلبات النظامية. نستخدم وسائل حماية تقنية وتنظيمية مناسبة، مع العلم أن أي وسيلة نقل أو تخزين إلكترونية لا يمكن ضمان أمانها بشكل مطلق.',
              ),
              const _PolicySection(
                title: '7. حقوقك واختياراتك',
                body:
                    'يمكنك مراجعة بعض بياناتك وتحديثها من داخل التطبيق، والتحكم في بعض الإشعارات والصلاحيات من إعدادات الجهاز، وطلب تصحيح بياناتك أو حذف حسابك وفق الإجراءات المتاحة. عند حذف الحساب قد نحتفظ ببيانات محدودة إذا كان ذلك ضروريًا للأمان أو لمنع إساءة الاستخدام أو للالتزام بالمتطلبات النظامية.',
              ),
              const _PolicySection(
                title: '8. خصوصية القُصّر',
                body:
                    'الخدمة موجهة للبالغين والمهنيين، وليست مخصصة للأطفال. إذا علمنا أن بيانات طفل جُمعت دون مسوغ مناسب، فسنتخذ خطوات معقولة لمعالجتها وحذفها وفقًا للمتطلبات السارية.',
              ),
              const _PolicySection(
                title: '9. تحديث السياسة والتواصل',
                body:
                    'قد نحدّث هذه السياسة عند الحاجة. سنعرض تاريخ آخر تحديث داخل التطبيق، وقد نستخدم إشعارًا مناسبًا عند وجود تغييرات جوهرية. للاستفسارات أو طلبات الخصوصية، استخدم قناة الدعم المعلنة داخل التطبيق أو وسيلة التواصل الرسمية المرتبطة بحسابك.',
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'باستخدامك للتطبيق، تقر بأنك قرأت هذه السياسة وفهمت كيفية معالجة البيانات الموضحة فيها.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  const _PolicySection({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
      child: AppSectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              body,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
