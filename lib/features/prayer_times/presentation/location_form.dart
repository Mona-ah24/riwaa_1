import 'package:flutter/material.dart';

import '../../../core/text_search.dart';
import '../../../core/widgets/riwaa_widgets.dart';
import '../domain/city.dart';
import '../domain/prayer_times_repository.dart';
import 'prayer_controller.dart';

class LocationForm extends StatefulWidget {
  const LocationForm({super.key, required this.controller});
  final PrayerController controller;
  @override
  State<LocationForm> createState() => _LocationFormState();
}

class _LocationFormState extends State<LocationForm> {
  @override
  void initState() {
    super.initState();
    // التحديد التلقائي لأول مرة فقط، حتى لا يلغي اختيارًا محفوظًا.
    if (!widget.controller.configured) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.controller.useCurrentLocation();
      });
    }
  }

  Future<void> _pick() async {
    final selected = await showModalBottomSheet<City>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => CityPicker(
        cities: widget.controller.cities,
        selected: widget.controller.city,
      ),
    );
    if (selected != null && mounted) {
      await widget.controller.selectCity(selected);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) {
      final c = widget.controller;
      return Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              onPressed: c.busy ? null : c.useCurrentLocation,
              icon: const Icon(Icons.my_location),
              label: const Text('استخدام موقع الجهاز'),
            ),
            const Muted(
              'بإذنك، تُرسل إحداثيات تقريبية إلى AlAdhan لحساب المواقيت.',
            ),
            if (c.busy) const Muted('جارٍ التحديث…'),
            if (c.useGps && c.locationFailure == null)
              Muted('تم تحديد موقعك: ${c.city?.nameAr ?? 'موقع الجهاز'}'),
            const SizedBox(height: 8),
            RowPanel(
              icon: Icons.location_city_outlined,
              title: c.city?.label ?? 'اختاري مدينتك',
              subtitle: 'قائمة المدن',
              onTap: c.busy ? null : _pick,
              trailing: const Icon(Icons.expand_more, size: 20),
            ),
            if (c.issue != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Muted(c.issue!),
              ),
            if (c.locationFailure != null)
              OutlinedButton.icon(
                onPressed: c.busy ? null : _pick,
                icon: const Icon(Icons.list),
                label: const Text('اختيار من القائمة'),
              ),
            if (c.fetchFailed)
              OutlinedButton.icon(
                onPressed: c.busy ? null : c.refresh,
                icon: const Icon(Icons.refresh),
                label: const Text('إعادة المحاولة'),
              ),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              initialValue: c.method,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'طريقة الحساب'),
              items: [
                for (final method in prayerMethods.entries)
                  DropdownMenuItem(
                    value: method.key,
                    child: Text(method.value, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: c.busy ? null : (x) => c.setMethod(x ?? 0),
            ),
            if (c.configured)
              TextButton(
                onPressed: c.busy ? null : c.clearLocation,
                child: const Text('إزالة الموقع'),
              ),
            if (c.snapshot case final s?)
              Muted(
                'الموقع الحالي للمواقيت: ${s.location}${s.cached ? ' (محفوظ)' : ''}.',
              ),
          ],
        ),
      );
    },
  );
}

class CityPicker extends StatefulWidget {
  const CityPicker({super.key, required this.cities, this.selected});
  final List<City> cities;
  final City? selected;
  @override
  State<CityPicker> createState() => _CityPickerState();
}

class _CityPickerState extends State<CityPicker> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final needle = searchKey(query);
    // آخر مدينة محفوظة تظهر أولًا ومعلّمة.
    final matches = [
      ?widget.selected,
      for (final city in widget.cities)
        if (city.id != widget.selected?.id) city,
    ].where((x) => searchKey(x.label).contains(needle)).toList();
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SizedBox(
        height: media.size.height * 0.6,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SearchBox(
                label: 'ابحثي عن مدينتك',
                onChanged: (value) => setState(() => query = value),
              ),
            ),
            if (matches.isEmpty) const Muted('لا توجد نتائج مطابقة.'),
            Expanded(
              child: ListView.builder(
                itemCount: matches.length,
                itemBuilder: (context, i) {
                  final city = matches[i];
                  final chosen = city.id == widget.selected?.id;
                  return ListTile(
                    selected: chosen,
                    title: Text(city.label),
                    trailing: chosen ? const Icon(Icons.check) : null,
                    onTap: () => Navigator.of(context).pop(city),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
