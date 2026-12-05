CREATE OR REPLACE FUNCTION public.get_admin_dashboard_metrics()
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF NOT public.is_admin() THEN
    RAISE EXCEPTION 'Access denied: Only admins can view dashboard metrics.';
  END IF;

  RETURN jsonb_build_object(
    'gross_revenue',
      (SELECT COALESCE(SUM(total_amount), 0)
       FROM public.ready_to_wear_order
       WHERE payment_status = 'success')
      +
      (SELECT COALESCE(SUM(payment_made), 0)
       FROM public.custom_order),
    'active_rtw_count',
      (SELECT COUNT(*)
       FROM public.ready_to_wear_order
       WHERE status IS DISTINCT FROM 'delivered'
         AND status IS DISTINCT FROM 'cancelled'),
    'active_bespoke_count',
      (SELECT COUNT(*)
       FROM public.custom_order
       WHERE status IS DISTINCT FROM 'delivered'
         AND status IS DISTINCT FROM 'cancelled'),
    'upcoming_fittings_count',
      (SELECT COUNT(*)
       FROM public.appointment
       WHERE status IN ('requested', 'confirmed'))
  );
END;
$$;

REVOKE ALL ON FUNCTION public.get_admin_dashboard_metrics() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.get_admin_dashboard_metrics() TO authenticated;
