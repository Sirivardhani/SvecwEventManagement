import { useState, useEffect } from 'react';
import { X, Download, Mail, Phone, User } from 'lucide-react';
import { supabase, EventRegistration, Event, Club } from '../lib/supabase';

type ViewRegistrationsModalProps = {
  eventId: string;
  onClose: () => void;
};

export default function ViewRegistrationsModal({
  eventId,
  onClose,
}: ViewRegistrationsModalProps) {
  const [event, setEvent] = useState<(Event & { clubs: Club }) | null>(null);
  const [registrations, setRegistrations] = useState<EventRegistration[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetchEventAndRegistrations();
  }, [eventId]);

  const fetchEventAndRegistrations = async () => {
    try {
      const { data: eventData, error: eventError } = await supabase
        .from('events')
        .select('*, clubs(*)')
        .eq('id', eventId)
        .single();

      if (eventError) throw eventError;
      setEvent(eventData);

      const { data: regData, error: regError } = await supabase
        .from('event_registrations')
        .select('*')
        .eq('event_id', eventId)
        .order('registered_at', { ascending: false });

      if (regError) throw regError;
      setRegistrations(regData || []);
    } catch (error) {
      console.error('Error fetching registrations:', error);
    } finally {
      setLoading(false);
    }
  };

  const exportToCSV = () => {
    if (registrations.length === 0) return;

    const headers = ['Name', 'Branch', 'Email', 'Phone', 'Year of Study', 'Why Join', 'Registered At'];
    const rows = registrations.map((reg) => [
      reg.student_name,
      reg.branch,
      reg.email,
      reg.phone,
      reg.additional_info?.yearOfStudy || '-',
      reg.additional_info?.whyJoin || '-',
      new Date(reg.registered_at).toLocaleString('en-IN'),
    ]);

    const csvContent = [
      headers.join(','),
      ...rows.map((row) => row.map((cell) => `"${cell}"`).join(',')),
    ].join('\n');

    const blob = new Blob([csvContent], { type: 'text/csv' });
    const url = window.URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `${event?.title.replace(/\s+/g, '_')}_registrations.csv`;
    a.click();
    window.URL.revokeObjectURL(url);
  };

  if (loading) {
    return (
      <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-50">
        <div className="bg-white rounded-2xl p-8">
          <div className="inline-block animate-spin rounded-full h-12 w-12 border-4 border-orange-500 border-t-transparent"></div>
        </div>
      </div>
    );
  }

  return (
    <div className="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center p-4 z-50">
      <div className="bg-white rounded-2xl max-w-5xl w-full max-h-[90vh] overflow-y-auto">
        <div className="sticky top-0 bg-white border-b border-gray-200 px-6 py-4 flex justify-between items-center">
          <div>
            <h2 className="text-2xl font-bold text-gray-900">{event?.title}</h2>
            <p className="text-sm text-gray-600">
              {registrations.length} registrations
            </p>
          </div>
          <div className="flex items-center space-x-2">
            {registrations.length > 0 && (
              <button
                onClick={exportToCSV}
                className="flex items-center space-x-2 px-4 py-2 bg-green-500 text-white rounded-lg hover:bg-green-600 transition"
              >
                <Download className="w-4 h-4" />
                <span className="text-sm font-medium">Export CSV</span>
              </button>
            )}
            <button
              onClick={onClose}
              className="p-2 hover:bg-gray-100 rounded-full transition"
            >
              <X className="w-6 h-6" />
            </button>
          </div>
        </div>

        <div className="p-6">
          {registrations.length === 0 ? (
            <div className="text-center py-12">
              <User className="w-16 h-16 text-gray-300 mx-auto mb-4" />
              <h3 className="text-xl font-semibold text-gray-900 mb-2">
                No Registrations Yet
              </h3>
              <p className="text-gray-600">Students will appear here once they register</p>
            </div>
          ) : (
            <div className="space-y-4">
              {registrations.map((registration) => (
                <div
                  key={registration.id}
                  className="bg-gray-50 rounded-xl p-6 hover:bg-gray-100 transition"
                >
                  <div className="flex justify-between items-start mb-4">
                    <div>
                      <h3 className="text-lg font-bold text-gray-900">
                        {registration.student_name}
                      </h3>
                      <p className="text-sm text-gray-600">
                        {registration.branch} -{' '}
                        {registration.additional_info?.yearOfStudy
                          ? `Year ${registration.additional_info.yearOfStudy}`
                          : 'Year not specified'}
                      </p>
                    </div>
                    <span className="text-xs text-gray-500">
                      {new Date(registration.registered_at).toLocaleDateString('en-IN', {
                        day: 'numeric',
                        month: 'short',
                        year: 'numeric',
                        hour: '2-digit',
                        minute: '2-digit',
                      })}
                    </span>
                  </div>

                  <div className="grid grid-cols-1 md:grid-cols-2 gap-3 mb-4">
                    <div className="flex items-center text-gray-600">
                      <Mail className="w-4 h-4 mr-2" />
                      <span className="text-sm">{registration.email}</span>
                    </div>
                    <div className="flex items-center text-gray-600">
                      <Phone className="w-4 h-4 mr-2" />
                      <span className="text-sm">{registration.phone}</span>
                    </div>
                  </div>

                  {registration.additional_info?.whyJoin && (
                    <div className="bg-white rounded-lg p-3">
                      <p className="text-xs font-medium text-gray-700 mb-1">
                        Why they want to join:
                      </p>
                      <p className="text-sm text-gray-600">
                        {registration.additional_info.whyJoin}
                      </p>
                    </div>
                  )}
                </div>
              ))}
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
